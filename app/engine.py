"""Micro Bridge's engine, mbrobot.exe: one process per seat, one command per line."""
import os
import re
import shutil
import subprocess
import tempfile
import threading

from bridge import SEAT_NAMES, SUIT_NAMES, SUITS

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
EXE = os.path.join(HERE, 'bin', 'mbrobot.exe')
VENDOR = os.path.join(ROOT, 'vendor', 'MicroBridge_SourceCode')
LONGEST_THINK = 180                 # seconds before a robot counts as stuck

SYSTEMS = [('SAY', 'Standard American (SAYC)'),
           ('BLL', 'Two over one game forcing')]


class EngineError(Exception):
    pass


def table_files(system):
    """The files of one bidding system: {name in capitals: path}."""
    files = {}
    # The vendor's own tables come last: its SAYC is newer than the copy in systems/.
    for source in (os.path.join(ROOT, 'systems', 'bidsys'), os.path.join(VENDOR, 'bidsys')):
        for name in os.listdir(source):
            if name.upper().endswith('.' + system):
                files[name.upper()] = os.path.join(source, name)
    return files


class Runtime:
    """The folder robots run from: settings (bin/MB.INI) and the tables of one bidding system (bidsys/)."""

    def __init__(self, system, level):
        self.system = system
        self.dir = tempfile.mkdtemp(prefix='microbridge-')
        self.bin = os.path.join(self.dir, 'bin')
        tables = os.path.join(self.dir, 'bidsys')
        os.mkdir(self.bin)
        os.mkdir(tables)
        for name, path in table_files(system).items():
            shutil.copy(path, os.path.join(tables, name))
        self.write_settings({
            'RobotMode': 1, 'PipeLog': 0, 'SocketLog': 0, 'AutomaticRecording': 0, 'Claim': 0, 'Concede': 0,
            'Language': 0, 'FixRandom': 1, 'PlayLevel': level,
            # Threads only pay off when it thinks long: the engine checks on them ten times a second.
            'ThreadNumberSetting': 4 if level >= 7 else 0,
            'BiddingSystemNS': system, 'BiddingSystemEW': system})

    def write_settings(self, values):
        with open(os.path.join(VENDOR, 'MBridge', 'Mb.ini'), encoding='latin-1') as f:
            text = f.read()
        for key, value in values.items():
            text, n = re.subn(rf'(?m)^{key}=.*$', f'{key}={value}', text)
            if not n:               # (it has PipeLog twice)
                raise EngineError(f"Micro Bridge's settings file has no {key}")
        with open(os.path.join(self.bin, 'MB.INI'), 'w', encoding='latin-1') as f:
            f.write(text)

    def close(self):
        shutil.rmtree(self.dir, ignore_errors=True)


class Robot:
    """One robot in one seat of one board. It is told only what that seat may know."""

    def __init__(self, runtime, board, seat):
        self.board, self.seat = board, seat
        self.calls_told = self.cards_told = 0
        self.dummy_told = False
        if not os.path.exists(EXE):
            raise EngineError('The engine is missing. Run: python build\\build-windows.py')
        try:
            self.process = subprocess.Popen(
                [EXE, 'stdio'], cwd=runtime.bin, env=dict(os.environ, MB_BIN_DIR=runtime.bin),
                stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                text=True, encoding='latin-1', bufsize=1, creationflags=subprocess.CREATE_NO_WINDOW)
        except OSError as e:
            if e.winerror == 1455:
                raise EngineError('Windows is out of memory. Close some other programs') from e
            raise EngineError(f"The engine couldn't be started: {e}") from e
        self.system = runtime.system

    def set_up(self):
        self.tell(f'SETROBOT {SEAT_NAMES[self.seat].upper()}')
        self.tell('SETSCORING IMP')
        self.tell(f'SETNSSYSTEM {self.system}')
        self.tell(f'SETEWSYSTEM {self.system}')
        self.tell(f'SETVULN {self.board.vul}')
        self.tell(f'SETDEALER {SEAT_NAMES[self.board.dealer].upper()}')
        self.tell_hand(self.seat)

    def send(self, command):
        watchdog = threading.Timer(LONGEST_THINK, self.kill)
        watchdog.start()
        try:
            self.process.stdin.write(command + '\n')
            self.process.stdin.flush()
            answer = self.process.stdout.readline()
        except (OSError, ValueError):
            answer = ''
        finally:
            watchdog.cancel()
        if not answer:
            raise EngineError(f'The {SEAT_NAMES[self.seat]} robot stopped after "{command}"')
        return answer.strip()

    def tell(self, command):
        answer = self.send(command)
        if answer != 'OK':
            raise EngineError(f'The {SEAT_NAMES[self.seat]} robot refused "{command}": {answer}')

    def tell_hand(self, seat):
        hand = '  '.join(f'{s}: ' + ''.join(c[0] for c in self.board.hands[seat] if c[1] == s) for s in SUITS)
        self.tell(f'SETHAND {seat}: {hand}')

    def catch_up(self):
        """Tell it every call and card it hasn't been told, and dummy's hand once that is on the table."""
        for call in self.board.calls[self.calls_told:]:
            self.tell(f'BIDMADE {call}')
            self.calls_told += 1
        for card in self.board.cards[self.cards_told:]:
            self.show_dummy()
            self.tell(f'PLAYMADE {card}')
            self.cards_told += 1
        self.show_dummy()

    def show_dummy(self):
        if self.cards_told and not self.dummy_told and self.seat != self.board.dummy:
            self.tell_hand(self.board.dummy)
            self.dummy_told = True

    def bid(self):
        """Its call, and what the call means."""
        self.catch_up()
        answer = self.send('BID')
        call = answer[:3].strip()
        if call not in self.board.legal_calls():
            raise EngineError(f'The {SEAT_NAMES[self.seat]} robot answered "{answer}" when asked to bid')
        self.calls_told += 1
        alert = answer.split('ALERT:', 1)[1].strip() if 'ALERT:' in answer else ''
        return call, Meaning(self.board.calls, call, alert, self.send('BIDINFO'))

    def meaning(self, call):
        """What the call would tell the table, if this seat made it now. Use a robot only once for this."""
        self.catch_up()
        self.tell(f'BIDMADE {call}')
        return Meaning(self.board.calls, call, '', self.send('BIDINFO'))

    def play(self):
        """Its card. Declarer's robot also plays dummy's cards."""
        self.catch_up()
        card = self.send('PLAY')
        if card not in self.board.legal_cards(self.board.turn):
            raise EngineError(f'The {SEAT_NAMES[self.seat]} robot answered "{card}" when asked to play')
        self.cards_told += 1
        return card

    def kill(self):
        try:
            self.process.kill()
        except OSError:
            pass

    def close(self):
        """End the process and wait for it, so that its files can be removed."""
        self.kill()
        self.process.wait()
        for pipe in (self.process.stdin, self.process.stdout):
            try:
                pipe.close()
            except OSError:
                pass


class Meaning:
    """alert: what's special about a call, or ''. text: that and the strength and lengths it shows."""

    def __init__(self, calls_before, call, alert, info):
        m = {k: (int(lo), int(hi)) for k, lo, hi in re.findall(r'(\w+)=(\d+)-(\d+)', info)}
        self.alert = alert or missing_alert(calls_before, call, m)
        shown = []
        if m:
            shown.append(span(*m['HCP'], 37, 'high card points'))
            shown += [span(*m[s], 13, SUIT_NAMES[s]) for s in SUITS]
        shown = ', '.join(x for x in shown if x)
        self.text = '. '.join(x.rstrip('.') for x in (self.alert, shown) if x)


def span(low, high, most, what):
    """'5 or more spades'; '' when the range says nothing. Micro Bridge's 'no limit' is `most` or more."""
    if high < low or (low == 0 and high >= most):
        return ''
    if high >= most:
        return f'{low} or more {what}'
    if low == 0:
        return f'at most {high} {what}'
    return f'{low} {what}' if low == high else f'{low} to {high} {what}'


def missing_alert(calls, call, info):
    """The alert for an artificial call that Micro Bridge itself doesn't alert (Stayman, a strong 2 clubs, ...),
    or ''. Follows missing_alert in server/mbseat.py: a new suit that promises no card in it is artificial."""
    if not info or call in ('P', 'X', 'XX'):
        return ''
    bids = [(i, c) for i, c in enumerate(calls) if c not in ('P', 'X', 'XX')]
    last = bids[-1] if bids else None
    after_partner = bool(last) and last[0] == len(calls) - 2 and calls[-1] == 'P'
    if call == '2N' and len(bids) == 1 and last[0] == len(calls) - 1 and last[1][1] != 'N' \
            and sum(info[s][0] >= 5 for s in SUITS) >= 2:
        return 'Unusual 2 notrump, two-suited'
    suit = call[1]
    if suit == 'N' or info[suit][0] > 0:
        return ''
    if call == '2C' and not bids:
        return 'Strong, artificial'
    if after_partner and ((call, last[1]) == ('2C', '1N') or ((call, last[1]) == ('3C', '2N') and len(bids) == 1)):
        return 'Stayman'
    if after_partner and last[1] == '4N' and call[0] == '5':
        return 'Artificial answer to 4 notrump'
    us = len(calls) % 2
    if any(c[1] == suit for i, c in bids if i % 2 == us):
        return ''
    if any(c[1] == suit for i, c in bids):
        return "Cue bid of the opponents' suit"
    return f'Artificial, does not promise {SUIT_NAMES[suit]}'
