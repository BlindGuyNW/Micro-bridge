"""Play whole boards with four Micro Bridge robots, one per seat, over the robot protocol.

    python3 -I mbtable.py linux   <mbrobot path>   <boards> [--seed N] [--set Key=Value ...] [--out file]
    python  -I mbtable.py windows <MBridge.exe>    <boards> [--seed N] [--out file]

linux:   each seat is `mbrobot stdio` (the headless build), one command per line. Its MB.INI is
         --ini (default: the maker's tournament INI in ../systems/ini, else the one beside mbrobot),
         with robot mode switched on (RobotMode=1, PipeLog=0) and --set values over it, written to a
         scratch folder (MB_BIN_DIR) with --bidsys (default ../systems/bidsys, else ../bidsys).
windows: each seat is MBridge.exe in robot mode, connected to a named pipe this script
         creates (RobotMode=1, the pipe name as its one argument; Robot/RobotInterface.txt).

The deals come from a seeded generator, so both builds get the same boards. Each board is
written as one JSON line: deal, auction with alerts, and the 52 cards in order. Compare
the two outputs to see whether the builds play alike.

Table rules (RobotInterface.txt): every robot gets its own hand; after each call or card,
the other three get BIDMADE/PLAYMADE; after the opening lead every robot except dummy gets
dummy's hand (SETHAND) straight after its PLAY/PLAYMADE; dummy's cards are asked of
declarer's robot.
"""
import argparse
import json
import os
import random
import subprocess
import sys
import time

SEATS = 'NESW'                       # clockwise
NAME = {'N': 'NORTH', 'E': 'EAST', 'S': 'SOUTH', 'W': 'WEST'}
SUITS = 'SHDC'
RANKS = 'AKQJT98765432'
VULS = ['NONE', 'NS', 'EW', 'ALL']


def scratch_bin(exe, settings, ini=None, bidsys=None):
    """A folder with MB.INI (ini, with settings over it) and ../bidsys."""
    import re
    import tempfile
    home = os.path.dirname(os.path.dirname(exe))
    ini = ini or next(f for f in (os.path.join(home, 'systems', 'ini', 'vsOtherRobot', 'Micro_N.INI'),
                                  os.path.join(os.path.dirname(exe), 'MB.INI')) if os.path.exists(f))
    bidsys = bidsys or next(d for d in (os.path.join(home, 'systems', 'bidsys'), os.path.join(home, 'bidsys'))
                            if os.path.isdir(d))
    work = tempfile.mkdtemp(prefix='mbtable-')
    os.mkdir(os.path.join(work, 'bin'))
    os.symlink(bidsys, os.path.join(work, 'bidsys'))
    lines, seen = [], set()
    for line in open(ini, encoding='latin-1').read().splitlines():
        m = re.match(r'^([^=;\[]+?)=', line)
        if m and m.group(1) in settings:
            line = f'{m.group(1)}={settings[m.group(1)]}'
            seen.add(m.group(1))
        lines.append(line)
    missing = [k for k in settings if k not in seen]
    if missing:      # the tournament INIs have no RobotMode: it belongs in [OneHand/Table Manager]
        i = lines.index('[OneHand/Table Manager]')
        lines[i + 1:i + 1] = [f'{k}={settings[k]}' for k in missing]
    open(os.path.join(work, 'bin', 'MB.INI'), 'w', encoding='latin-1').write('\n'.join(lines) + '\n')
    return os.path.join(work, 'bin')


class LinuxEngine:
    bin_dir = None      # set by main()

    def __init__(self, exe, seat):
        self.seat = seat
        self.p = subprocess.Popen([exe, 'stdio'], cwd=self.bin_dir, stdin=subprocess.PIPE,
                                  env=dict(os.environ, MB_BIN_DIR=self.bin_dir),
                                  stdout=subprocess.PIPE, text=True, encoding='latin-1', bufsize=1)

    def send(self, cmd):
        self.p.stdin.write(cmd + '\n')
        self.p.stdin.flush()
        line = self.p.stdout.readline()
        if not line:
            raise RuntimeError(f'{self.seat}: engine ended after {cmd!r}')
        return line.rstrip('\r\n')

    def close(self):
        try:
            self.send('QUIT')
        except Exception:
            pass
        self.p.wait(timeout=10)


class WindowsEngine:
    """MBridge.exe as a pipe client: we create the pipe, start it, and talk in messages."""

    def __init__(self, exe, seat):
        import _winapi
        self.w = _winapi
        self.seat = seat
        name = rf'\\.\pipe\mbtable_{os.getpid()}_{seat}'
        self.h = _winapi.CreateNamedPipe(
            name, _winapi.PIPE_ACCESS_DUPLEX,
            _winapi.PIPE_TYPE_MESSAGE | _winapi.PIPE_READMODE_MESSAGE | _winapi.PIPE_WAIT,
            1, 4096, 4096, 0, _winapi.NULL)
        self.p = subprocess.Popen([exe, name], cwd=os.path.dirname(exe))
        _winapi.ConnectNamedPipe(self.h, _winapi.NULL)

    def send(self, cmd):
        self.w.WriteFile(self.h, cmd.encode('latin-1'))
        data, _ = self.w.ReadFile(self.h, 4096)
        return data.decode('latin-1').rstrip('\r\n')

    def close(self):
        try:
            self.send('QUIT')
        except Exception:
            pass
        try:
            self.p.wait(timeout=20)
        except Exception:
            self.p.kill()
        self.w.CloseHandle(self.h)


def deal(rng):
    cards = [s + r for s in SUITS for r in RANKS]
    rng.shuffle(cards)
    return {seat: sorted(cards[i * 13:(i + 1) * 13], key=lambda c: (SUITS.index(c[0]), RANKS.index(c[1])))
            for i, seat in enumerate(SEATS)}


def hand_text(cards):
    return '  '.join(f'{s}: ' + ''.join(c[1] for c in cards if c[0] == s) for s in SUITS)


def nxt(seat, k=1):
    return SEATS[(SEATS.index(seat) + k) % 4]


def call_of(answer):
    """'2H  ALERT:Jacoby transfer.' -> ('2H', 'Jacoby transfer.')"""
    call = answer[:3].strip()
    alert = answer.split('ALERT:', 1)[1].strip() if 'ALERT:' in answer else None
    return call, alert


def play_board(engines, board, hands, dealer, vul, scoring, system, first):
    for seat, e in engines.items():
        setup = ([] if first else ['NEW']) + [
            f'SETROBOT {NAME[seat]}', f'SETSCORING {scoring}', f'SETNSSYSTEM {system}', f'SETEWSYSTEM {system}',
            f'SETVULN {vul}', f'SETDEALER {NAME[dealer]}', f'SETHAND {seat}: {hand_text(hands[seat])}']
        for cmd in setup:
            ans = e.send(cmd)
            if ans != 'OK':
                raise RuntimeError(f'{seat}: {cmd!r} -> {ans!r}')

    auction, seat, passes, opened = [], dealer, 0, False
    contract = None
    while True:
        t = time.time()
        call, alert = call_of(engines[seat].send('BID'))
        auction.append({'seat': seat, 'call': call, 'alert': alert, 's': round(time.time() - t, 2)})
        for other in SEATS:
            if other != seat:
                ans = engines[other].send(f'BIDMADE {call}')
                if ans != 'OK':
                    raise RuntimeError(f'{other}: BIDMADE {call} -> {ans!r}')
        if call == 'P':
            passes += 1
        else:
            passes, opened = 0, True
        if (opened and passes == 3) or (not opened and passes == 4):
            break
        seat = nxt(seat)
    bids = [a for a in auction if a['call'] not in ('P', 'X', 'XX')]
    if not bids:
        return {'board': board, 'dealer': dealer, 'vul': vul, 'hands': {s: hand_text(h) for s, h in hands.items()},
                'auction': auction, 'contract': 'passed out', 'play': []}
    last = bids[-1]
    strain = last['call'][1]
    side = 'NS' if last['seat'] in 'NS' else 'EW'
    declarer = next(a['seat'] for a in auction if a['seat'] in side and a['call'] not in ('P', 'X', 'XX') and a['call'][1] == strain)
    dummy = nxt(declarer, 2)
    after = [x['call'] for x in auction[auction.index(last) + 1:]]
    dbl = 'XX' if 'XX' in after else 'X' if 'X' in after else ''
    contract = last['call'] + dbl + ' by ' + declarer

    remaining = {s: list(h) for s, h in hands.items()}
    play, leader = [], nxt(declarer)
    for trick in range(13):
        seat, cards = leader, []
        for k in range(4):
            asked = declarer if seat == dummy else seat
            t = time.time()
            card = engines[asked].send('PLAY')
            if len(card) != 2 or (card[1] + card[0]) not in remaining[seat]:
                raise RuntimeError(f'board {board} trick {trick + 1}: {asked} for {seat} answered {card!r}')
            remaining[seat].remove(card[1] + card[0])
            play.append({'seat': seat, 'card': card, 's': round(time.time() - t, 2)})
            for other in SEATS:
                if other != asked:
                    ans = engines[other].send(f'PLAYMADE {card}')
                    if ans != 'OK':
                        raise RuntimeError(f'{other}: PLAYMADE {card} -> {ans!r}')
            if trick == 0 and k == 0:          # dummy goes down after the opening lead
                for other in SEATS:
                    if other != dummy:
                        ans = engines[other].send(f'SETHAND {dummy}: {hand_text(hands[dummy])}')
                        if ans != 'OK':
                            raise RuntimeError(f'{other}: SETHAND dummy -> {ans!r}')
            cards.append((seat, card))
            seat = nxt(seat)
        led = cards[0][1][1]
        trump = None if strain == 'N' else strain

        def power(c):
            return (2 if c[1] == trump else 1 if c[1] == led else 0, -RANKS.index(c[0]))
        leader = max(cards, key=lambda sc: power(sc[1]))[0]
    return {'board': board, 'dealer': dealer, 'vul': vul, 'hands': {s: hand_text(h) for s, h in hands.items()},
            'auction': auction, 'contract': contract, 'play': play}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('kind', choices=['linux', 'windows'])
    ap.add_argument('exe')
    ap.add_argument('boards', type=int)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--first', type=int, default=1, help='first board number')
    ap.add_argument('--system', default='SAY')
    ap.add_argument('--scoring', default='IMP')
    ap.add_argument('--out')
    ap.add_argument('--ini', help='linux: the MB.INI to start from')
    ap.add_argument('--bidsys', help='linux: the folder of tables')
    ap.add_argument('--set', action='append', default=[], metavar='Key=Value',
                    help='linux: an MB.INI value, e.g. PlayLevel=8 or ThreadNumberSetting=4')
    a = ap.parse_args()
    Engine = LinuxEngine if a.kind == 'linux' else WindowsEngine
    exe = os.path.abspath(a.exe)
    if a.kind == 'linux':
        settings = {'RobotMode': '1', 'PipeLog': '0'}
        settings.update(kv.split('=', 1) for kv in a.set)
        LinuxEngine.bin_dir = scratch_bin(exe, settings, a.ini, a.bidsys)
    engines = {s: Engine(exe, s) for s in SEATS}
    out = open(a.out, 'w') if a.out else sys.stdout
    try:
        for b in range(a.first, a.first + a.boards):
            rng = random.Random(a.seed * 100000 + b)
            hands = deal(rng)
            dealer = SEATS[(b - 1) % 4]
            vul = VULS[[0, 1, 2, 3, 1, 2, 3, 0, 2, 3, 0, 1, 3, 0, 1, 2][(b - 1) % 16]]
            t = time.time()
            rec = play_board(engines, b, hands, dealer, vul, a.scoring, a.system, first=(b == a.first))
            rec['seconds'] = round(time.time() - t, 1)
            out.write(json.dumps(rec) + '\n')
            out.flush()
            print(f'board {b}: {rec["contract"]}, {rec["seconds"]} s', file=sys.stderr)
    finally:
        for e in engines.values():
            e.close()


if __name__ == '__main__':
    main()
