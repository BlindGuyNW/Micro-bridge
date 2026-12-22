"""Micro Bridge as a Seat Robot API server (GET /, /bid, /lead, /play), on the headless mbrobot.

    python3 -I mbseat.py            # listens on $MB_PORT (default 8080)

Every request is answered by a fresh mbrobot process in a scratch folder of its own: it is
told the deal, the auction so far (BIDMADE, every call, the robot's own included) and the
cards so far (PLAYMADE), and is then asked one BID or PLAY. Nothing is kept between requests,
so the same request always gets the same answer, and seats never share what they know.

Which tables, settings and carding a request gets (../systems/systems.json):
  - ourSystem picks what Micro Bridge plays: its own card ("MicroBridge", the default), or
    Brill-21GF (BLL), GIB-BBO (GBO) or MicroBridge-Sayc (SAY) for both sides.
  - With its own card, the opponents' half is the pair made for the robot it meets, found by
    theirSystem or, failing that, by the opponents' player names (north/east/south/west).
  - Each side starts from the maker's tournament MB.INI; the opponents' leads and signals come
    from systems/carding (theirCarding, else the robot's own), and ours from ourCarding if given.
  - If partner is not Micro Bridge (player names differ), NetworkPlayerMode=1, as the maker advises.

Environment (all optional):
  MB_HOME            the folder with bin/mbrobot and systems/. Default: the folder above this script's.
  MB_SYSTEMS_DIR     the systems folder (default $MB_HOME/systems)
  MB_PORT            8080
  MB_PLAY_LEVEL      1-9, default 9 (PlayLevel)
  MB_THREADS         ThreadNumberSetting: 0,1,2,4,6,8,12,16; default 4. -1 lets Micro Bridge pick by
                     CPU count, which makes the answers depend on the host.
  MB_INI_SET         more MB.INI values, "Key=Value;Key=Value", over everything else
  MB_DEFAULT_SYSTEM  what it plays when a request names no ourSystem (default: systems.json's)
  MB_WORKERS         robots thinking at once (default 2); more requests wait their turn
  MB_TIMEOUT_S       seconds one robot may take (default 280; tables wait 300 per request)
  MB_LOG_DIR         if set, each request's command/answer transcript is written there
  MB_BIDSYS_EXTRA    more folders of tables, ':'-separated, over the built-in ones (your own systems)
"""
import itertools
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlsplit

HERE = os.path.dirname(os.path.abspath(__file__))
MB_HOME = os.environ.get('MB_HOME') or os.path.dirname(HERE)
EXE = os.path.join(MB_HOME, 'bin', 'mbrobot')
SYSDIR = os.environ.get('MB_SYSTEMS_DIR') or os.path.join(MB_HOME, 'systems')
EXTRA = [d for d in (os.environ.get('MB_BIDSYS_EXTRA') or '').split(':') if d]
PORT = int(os.environ.get('MB_PORT', '8080'))
LEVEL = int(os.environ.get('MB_PLAY_LEVEL', '9'))
THREADS = int(os.environ.get('MB_THREADS', '4'))
TIMEOUT = float(os.environ.get('MB_TIMEOUT_S', '280'))
WORKERS = threading.BoundedSemaphore(int(os.environ.get('MB_WORKERS', '2')))
LOG_DIR = os.environ.get('MB_LOG_DIR') or None
VERSION_FILE = os.path.join(MB_HOME, 'VERSION')

SEATS = 'NESW'
NAME = {'N': 'NORTH', 'E': 'EAST', 'S': 'SOUTH', 'W': 'WEST'}
RANKS = 'AKQJT98765432'
counter = itertools.count(1)

CONF = json.load(open(os.path.join(SYSDIR, 'systems.json'), encoding='utf-8'))
PLAYS = CONF['plays']
DEFAULT_SYSTEM = os.environ.get('MB_DEFAULT_SYSTEM') or CONF['default']
CARDINGS = []                       # the carding files, each as a dict with '_file'
for _f in sorted(os.listdir(os.path.join(SYSDIR, 'carding'))):
    if _f.endswith('.json'):
        _c = json.load(open(os.path.join(SYSDIR, 'carding', _f), encoding='utf-8'))
        _c['_file'] = _f[:-5]
        CARDINGS.append(_c)
BIDSYS = {}                          # tournament set -> merged table folder (filled at start)


def same(a, b):
    return (a or '').lower() == (b or '').lower()


class BadRequest(Exception):
    pass


def installed(code):
    return all(os.path.exists(os.path.join(d, f'CONVEN.{code}')) for d in BIDSYS.values())


def find_system(name):
    """A key of PLAYS by name, ignoring case."""
    return next((k for k in PLAYS if same(k, name)), None)


def find_opponent(their_system, robot_names):
    """The opponents entry for theirSystem, else for one of the opponents' robot names."""
    for e in CONF['opponents']:
        if any(same(n, their_system) for n in e['systems']):
            return e, their_system
    for r in robot_names:
        for e in CONF['opponents']:
            if any(same(n, r) for n in e['robots']):
                return e, r
    return None, None


def find_carding(name, fallback=None):
    """A carding by name: a file whose system or robots holds the name, else the entry's file."""
    if not name or same(name, 'none'):
        return None
    for c in CARDINGS:
        if same(c.get('system'), name) or any(same(r, name) for r in c.get('robots') or []):
            return c
    if fallback:
        return next((c for c in CARDINGS if same(c['_file'], fallback)), None)
    return None


def carding_by_card(name):
    """A carding by a card name (ourCarding, theirCarding): the file systems.json gives that card,
    else one whose system or robots holds the name."""
    if not name or same(name, 'none'):
        return None
    for k, v in PLAYS.items():
        if same(k, name) and v.get('carding'):
            return find_carding(v['carding'])
    for e in CONF['opponents']:
        if any(same(n, name) for n in e['systems']):
            return find_carding(name, e.get('carding'))
    for k, v in CONF.get('cardingCards', {}).items():
        if same(k, name):
            return next((c for c in CARDINGS if same(c['_file'], v)), None)
    return find_carding(name)


def carding_values(c):
    """MB.INI [Signals] keys (without NS/EW) for a carding; the mapping microbridge-tm-connect.ps1
    found by setting each option in Options > Signals and reading what Micro Bridge saved."""
    v = {}
    length = {'fourthBest': 0, 'secondFourth': 0, 'fourthBestFromHonours': 0, 'thirdAndLowest': 1,
              'thirdFifth': 1, 'count': 1, 'parity': 2}
    three = {'top': 0, 'middle': 1, 'lowest': 2}
    more = {'top': 0, 'second': 1, 'asLength': 2}
    for strain, k in (('suit', 'Suit'), ('notrump', 'Nt')):
        l = (c.get('leads') or {}).get(strain) or {}
        for key, table, src in ((f'LeadFromAK{k}', {'ace': 1, 'king': 0}, 'fromAK'),
                                (f'LengthLead{k}', length, 'length'),
                                (f'LeadFromxxx{k}', three, 'fromThreeSmall'),
                                (f'LeadFromxxxx{k}', more, 'fromFourSmall'),
                                (f'LeadFromxxxxx{k}', more, 'fromFiveSmall'),
                                (f'RusinowLead{k}', {'top': 0, 'rusinow': 2}, 'touchingHonours')):
            if str(l.get(src)) in table:
                v[key] = table[str(l.get(src))]
    if c.get('system') != 'MicroBridge':        # the 9xxx exception is Micro Bridge's own
        v['LeadFrom9xxx'] = 0
    s = c.get('signals') or {}
    on_decl = [(s.get('onDeclarersLead') or {}).get(x) for x in ('suit', 'notrump')]
    if None not in on_decl:
        v['CountSignal'] = int('count' in on_decl)
    if s.get('count'):
        v['UpsideDownCount'] = int(s['count'] == 'highLowOdd')
    if s.get('attitude'):
        v['UpsideDownAttitude'] = int(s['attitude'] == 'lowEncourages')
    return v


def trust_values(c):
    """The Computer tab: as declarer, believe the opponents' signals only where they give them."""
    s = c.get('signals') or {}
    leads = c.get('leads') or {}
    given = [(s.get(a) or {}).get(b) for a in ('onPartnersLead', 'onDeclarersLead', 'discards')
             for b in ('suit', 'notrump')]
    t = {'TrustLengthLead': int(any((leads.get(x) or {}).get('length') is not None for x in ('suit', 'notrump')))}
    if None not in given:
        t['TrustAttitude'] = int('attitude' in given)
        t['TrustCount'] = int('count' in given)
    return t


def plan(q, seat):
    """Tables, tournament set, MB.INI values and a note, for this request."""
    ours = find_system(q.get('ourSystem') or DEFAULT_SYSTEM)
    if not ours:
        raise BadRequest(f"'ourSystem' {q.get('ourSystem')} is not one of {', '.join(PLAYS)}")
    side = 'NS' if seat in 'NS' else 'EW'
    other = 'EW' if side == 'NS' else 'NS'
    partner, lho, rho = (q.get(k) for k in ({'N': 'south', 'S': 'north', 'E': 'west', 'W': 'east'}[seat],
                                            {'N': 'east', 'E': 'south', 'S': 'west', 'W': 'north'}[seat],
                                            {'N': 'west', 'E': 'north', 'S': 'east', 'W': 'south'}[seat]))
    me = q.get({'N': 'north', 'E': 'east', 'S': 'south', 'W': 'west'}[seat])
    entry, matched = find_opponent(q.get('theirSystem'), [n for n in (lho, rho) if n])
    if PLAYS[ours]['tables'] == 'byOpponent':
        tables = (entry or CONF['unknownOpponent'])['tables']
        if not (installed(tables[0]) and installed(tables[1])):
            tables = CONF['unknownOpponent']['tables']
    else:
        tables = PLAYS[ours]['tables']
    tset = next((k for k, v in CONF['tournamentSets'].items() if k != 'comment' and tables[0] in v), 'vsOtherRobot')
    values = {'RobotMode': '1', 'PipeLog': '0', 'PlayLevel': str(LEVEL), 'ThreadNumberSetting': str(THREADS),
              'Claim': '0', 'Concede': '0', 'FixRandom': '1', 'Language': '0',
              'NetworkPlayerMode': '1' if (me and partner and not same(me, partner)) else '0'}
    notes = [f'{ours}: {tables[0]}/{tables[1]}' + (f' for {matched}' if matched else '')]
    their_c = carding_by_card(q.get('theirCarding')) or (
        find_carding(matched, entry.get('carding')) if entry else None)
    our_c = carding_by_card(q.get('ourCarding'))
    for c, sd in ((our_c, side), (their_c, other)):
        if c:
            values.update({f'{k}{sd}': str(v) for k, v in carding_values(c).items()})
    if their_c:
        values.update({k: str(v) for k, v in trust_values(their_c).items()})
        notes.append(f'their carding {their_c["_file"]}')
    if our_c:
        notes.append(f'our carding {our_c["_file"]}')
    for pair in (os.environ.get('MB_INI_SET') or '').split(';'):
        if '=' in pair:
            k, v = pair.split('=', 1)
            values[k.strip()] = v.strip()
    ns, ew = (tables[0], tables[1]) if side == 'NS' else (tables[1], tables[0])
    return {'ns': ns, 'ew': ew, 'set': tset, 'side': side, 'ini': values, 'note': ', '.join(notes)}


# Keys a tournament MB.INI lacks, and the section they go in.
ADD_TO = {'RobotMode': 'OneHand/Table Manager', 'NetworkPlayerMode': 'OneHand/Table Manager'}


def write_ini(path, p):
    """The maker's tournament MB.INI for the side, with this request's values over it."""
    base = os.path.join(SYSDIR, 'ini', p['set'], 'Micro_N.INI' if p['side'] == 'NS' else 'Micro_E.INI')
    values, seen, out = p['ini'], set(), []
    for line in open(base, encoding='latin-1').read().splitlines():
        m = re.match(r'^([^=;\[]+?)=', line)
        if m and m.group(1) in values:
            out.append(f'{m.group(1)}={values[m.group(1)]}')
            seen.add(m.group(1))
        else:
            out.append(line)
    for k in [k for k in values if k not in seen]:
        if k not in ADD_TO:
            raise RuntimeError(f'{os.path.basename(base)} has no {k}')
        i = next(n for n, line in enumerate(out) if line.strip() == f'[{ADD_TO[k]}]')
        out.insert(i + 1, f'{k}={values[k]}')
    open(path, 'w', encoding='latin-1', newline='\r\n').write('\n'.join(out) + '\n')


# ---- encodings -------------------------------------------------------------------------

def mb_hand(api_hand, what):
    h = (api_hand or '').replace('_', '.').upper()
    parts = h.split('.')
    if len(parts) != 4 or sum(len(p) for p in parts) != 13 or any(c not in RANKS for p in parts for c in p):
        raise BadRequest(f"'{what}' must be 13 cards as spades.hearts.diamonds.clubs, e.g. AKQ2.J54.T98.762")
    return '  '.join(f'{s}: {p}' for s, p in zip('SHDC', parts))


def ctx_calls(ctx):
    ctx = (ctx or '').strip()
    if '-' in ctx.replace('--', ''):
        ctx = ''.join({'P': '--', 'X': 'Db', 'XX': 'Rd'}.get(t, t) for t in ctx.split('-') if t)
    if len(ctx) % 2:
        raise BadRequest("'ctx' must be two-character tokens (1S, --, Db, Rd)")
    calls = []
    for i in range(0, len(ctx), 2):
        t = ctx[i:i + 2]
        mb = {'--': 'P', 'Db': 'X', 'Rd': 'XX'}.get(t)
        if mb is None:
            if not re.fullmatch(r'[1-7][CDHSN]', t.upper()):
                raise BadRequest(f"'ctx' token '{t}' is not a call")
            mb = t.upper()
        calls.append(mb)
    return calls


def api_call(mb):
    return {'P': '--', 'X': 'Db', 'XX': 'Rd'}.get(mb, mb)


def played_cards(played):
    p = (played or '').upper()
    if len(p) % 2:
        raise BadRequest("'played' must be two-character cards (SA, H7, ...)")
    cards = [p[i:i + 2] for i in range(0, len(p), 2)]
    for c in cards:
        if c[0] not in 'SHDC' or c[1] not in RANKS:
            raise BadRequest(f"'played' card '{c}' is not a card")
    if len(set(cards)) != len(cards):
        raise BadRequest("'played' has a card twice")
    return cards


def nxt(seat, k=1):
    return SEATS[(SEATS.index(seat) + k) % 4]


def auction_state(dealer, calls):
    """(finished, contract) where contract = (level, strain, declarer, doubled) or None if passed out."""
    last_bid, opened, passes = None, False, 0
    for i, c in enumerate(calls):
        if c == 'P':
            passes += 1
        else:
            passes = 0
            if c not in ('X', 'XX'):
                last_bid = i
                opened = True
    finished = (opened and passes >= 3) or (not opened and len(calls) >= 4)
    if last_bid is None:
        return finished, None
    bidder = nxt(dealer, last_bid)
    strain = calls[last_bid][1]
    declarer = next(nxt(dealer, i) for i, c in enumerate(calls)
                    if c not in ('P', 'X', 'XX') and c[1] == strain and nxt(dealer, i) in (bidder, nxt(bidder, 2)))
    after = calls[last_bid + 1:]
    doubled = 'XX' if 'XX' in after else 'X' if 'X' in after else ''
    return finished, (int(calls[last_bid][0]), strain, declarer, doubled)


def card_owner(contract, cards):
    """The seat owing the next card after `cards`."""
    level, strain, declarer, _ = contract
    trump = None if strain == 'N' else strain
    leader = nxt(declarer)
    full = len(cards) - len(cards) % 4
    for t in range(0, full, 4):
        trick = cards[t:t + 4]
        led = trick[0][0]

        def power(c):
            return (2 if c[0] == trump else 1 if c[0] == led else 0, -RANKS.index(c[1]))
        leader = nxt(leader, max(range(4), key=lambda k: power(trick[k])))
    return nxt(leader, len(cards) % 4)


def missing_alert(calls, call, info):
    """The alert for an artificial call Micro Bridge itself does not alert (Stayman, a strong 2C, the
    unusual 2NT, a cue bid ...), or None. Judged by the lengths the call shows (BIDINFO): a suit bid that
    promises no card in its suit, first bid by this side, is artificial. calls: the auction before it."""
    least = {s: int(n) for s, n in re.findall(r'\b([CDHS])=(\d+)-', info or '')}
    if len(least) != 4 or not re.fullmatch(r'[1-7][CDHSN]', call):
        return None
    bids = [(i, c) for i, c in enumerate(calls) if c not in ('P', 'X', 'XX')]
    last = bids[-1] if bids else None
    partners = bool(last) and last[0] == len(calls) - 2 and calls[-1] == 'P'      # partner bid, then a pass
    if call == '2N' and len(bids) == 1 and last[0] == len(calls) - 1 and last[1][1] != 'N' \
            and sum(n >= 5 for n in least.values()) >= 2:
        return 'Unusual 2NT, two-suited.'
    suit = call[1]
    if suit == 'N' or least[suit] > 0:
        return None
    if call == '2C' and not bids:
        return 'Strong, artificial.'
    if partners and ((call, last[1]) == ('2C', '1N') or ((call, last[1]) == ('3C', '2N') and len(bids) == 1)):
        return 'Stayman.'
    if partners and last[1] == '4N' and call[0] == '5':
        return 'Artificial answer to 4NT.'
    side = len(calls) % 2
    if any(c[1] == suit for i, c in bids if i % 2 == side):
        return None                               # a suit this side has already bid
    if any(c[1] == suit for i, c in bids):
        return "Cue bid of the opponents' suit."
    return f'Artificial, does not promise !{suit}.'


def describe(alert_text, info):
    """Explanation: Micro Bridge's alert text, then the ranges its call shows (BIDINFO)."""
    parts = []
    if alert_text:
        parts.append(alert_text.rstrip())
    m = re.fullmatch(r'HCP=(\d+)-(\d+),Total=(\d+)-(\d+),C=(\d+)-(\d+),D=(\d+)-(\d+),H=(\d+)-(\d+),S=(\d+)-(\d+)\.?', info or '')
    if m:
        n = list(map(int, m.groups()))
        shown = []
        if n[0] > 0 or n[1] < 37:                 # Micro Bridge's "no limit" is 0-40
            shown.append(f'{n[0]}+ HCP' if n[1] >= 37 else f'{n[0]}-{n[1]} HCP')
        for name, lo, hi in (('!S', n[10], n[11]), ('!H', n[8], n[9]), ('!D', n[6], n[7]), ('!C', n[4], n[5])):
            if (lo, hi) != (0, 13) and hi >= lo:
                shown.append(f'{lo}+ {name}' if hi == 13 else f'{lo}-{hi} {name}')
        if shown:
            parts.append(', '.join(shown))
    if len(parts) == 2 and parts[0][-1:] not in '.!?':
        parts[0] += ';'
    return ' '.join(parts)


# ---- one engine, one request -----------------------------------------------------------

def run_engine(commands, board, kind, pl):
    """Start a fresh mbrobot in a scratch folder (MB.INI and tables of plan pl), send the commands,
    return the answers."""
    with WORKERS:
        work = tempfile.mkdtemp(prefix='mbreq-')
        try:
            # mbrobot reads MB.INI from $MB_BIN_DIR and the systems from $MB_BIN_DIR/../bidsys.
            os.mkdir(os.path.join(work, 'bin'))
            os.symlink(BIDSYS[pl['set']], os.path.join(work, 'bidsys'))
            write_ini(os.path.join(work, 'bin', 'MB.INI'), pl)
            p = subprocess.Popen([EXE, 'stdio'], cwd=os.path.join(work, 'bin'),
                                 env=dict(os.environ, MB_BIN_DIR=os.path.join(work, 'bin')),
                                 stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                 text=True, encoding='latin-1', bufsize=1)
            timer = threading.Timer(TIMEOUT, p.kill)
            timer.start()
            answers, transcript = [], []
            try:
                for cmd in commands:
                    p.stdin.write(cmd + '\n')
                    p.stdin.flush()
                    a = p.stdout.readline()
                    if not a:
                        err = p.stderr.read()[-2000:]
                        raise RuntimeError(f'Micro Bridge stopped after {cmd!r}' + (f': {err.strip()}' if err.strip() else
                                           ' (timed out)' if not timer.is_alive() else ''))
                    a = a.rstrip('\r\n')
                    answers.append(a)
                    transcript.append(f'<R>{cmd}\n<S>{a}')
                p.stdin.write('QUIT\n')
                p.stdin.flush()
            finally:
                timer.cancel()
                try:
                    p.kill()
                except Exception:
                    pass
                p.wait()
                if LOG_DIR:
                    n = next(counter)
                    with open(os.path.join(LOG_DIR, f'{time.strftime("%Y%m%d-%H%M%S")}-{n:05d}-{board or "x"}-{kind}.log'),
                              'w', encoding='latin-1') as f:
                        f.write(f'# {pl["note"]}; INI set {pl["set"]}\n' + '\n'.join(transcript) + '\n')
            return answers
        finally:
            shutil.rmtree(work, ignore_errors=True)


def setup_commands(q, seat):
    """The robot's set-up commands, and the plan (tables, INI) they go with."""
    dealer = q['dealer']
    p = plan(q, seat)
    vul = {'NONE': 'NONE', '': 'NONE', 'NS': 'NS', 'EW': 'EW', 'ALL': 'ALL', 'BOTH': 'ALL'}.get(q.get('vul', '').upper())
    if vul is None:
        raise BadRequest("'vul' must be None, NS, EW or All")
    mt = (q.get('matchtype') or q.get('tournament') or q.get('scoring') or 'IMP').upper()
    scoring = 'MP' if mt in ('MP', 'MATCHPOINT', 'MATCHPOINTS', 'PAIRS') else 'IMP'
    return [f'SETROBOT {NAME[seat]}', f'SETSCORING {scoring}', f'SETNSSYSTEM {p["ns"]}', f'SETEWSYSTEM {p["ew"]}',
            f'SETVULN {vul}', f'SETDEALER {NAME[dealer]}', f'SETHAND {seat}: {mb_hand(q.get("hand"), "hand")}'], p


def common(q):
    for k in ('seat', 'dealer'):
        v = (q.get(k) or '').upper()
        if v not in SEATS or len(v) != 1:
            raise BadRequest(f"Missing or bad '{k}' parameter (N, E, S or W)")
        q[k] = v
    if 'hand' not in q:
        raise BadRequest("Missing 'hand' parameter")
    if 'ctx' not in q:
        raise BadRequest("Missing 'ctx' parameter")
    return ctx_calls(q['ctx'])


def bid(q):
    calls = common(q)
    seat, dealer = q['seat'], q['dealer']
    finished, _ = auction_state(dealer, calls)
    if finished:
        raise BadRequest('The auction is over')
    if nxt(dealer, len(calls)) != seat:
        raise BadRequest(f"Not {seat}'s call: {nxt(dealer, len(calls))} is to call after {len(calls)} call(s)")
    setup, p = setup_commands(q, seat)
    cmds = setup + [f'BIDMADE {c}' for c in calls] + ['BID', 'BIDINFO']
    answers = run_engine(cmds, q.get('board') or q.get('dealno'), 'bid', p)
    for c, a in zip(cmds, answers):
        if c != 'BID' and c != 'BIDINFO' and a != 'OK':
            raise RuntimeError(f'Micro Bridge refused {c!r}: {a}')
    ans, info = answers[-2], answers[-1]
    call = ans[:3].strip()
    if call not in ('P', 'X', 'XX') and not re.fullmatch(r'[1-7][CDHSN]', call):
        raise RuntimeError(f'Micro Bridge answered {ans!r} to BID')
    alert_text = ans.split('ALERT:', 1)[1].strip() if 'ALERT:' in ans else None
    alert = alert_text or missing_alert(calls, call, info)
    return {'bid': api_call(call), 'alert': alert_text is not None or alert is not None,
            'explanation': describe(alert, info),
            'model': 'MicroBridge', 'mbAlert': alert_text, 'mbInfo': info, 'mbPlan': p['note']}


def card(q, lead):
    calls = common(q)
    seat, dealer = q['seat'], q['dealer']
    finished, contract = auction_state(dealer, calls)
    if not finished:
        raise BadRequest('The auction is not over')
    cards = [] if lead else played_cards(q.get('played'))
    if contract is None or len(cards) == 52:
        return {'boardOver': True}
    _, _, declarer, _ = contract
    dummy = nxt(declarer, 2)
    owner = card_owner(contract, cards)
    if seat == dummy:
        raise BadRequest(f'{seat} is dummy: dummy\'s cards are asked of declarer ({declarer})')
    if owner != seat and not (owner == dummy and seat == declarer):
        raise BadRequest(f"Not {seat}'s turn: {owner} is on play after {len(cards)} card(s)")
    setup, p = setup_commands(q, seat)
    cmds = setup + [f'BIDMADE {c}' for c in calls]
    if cards:
        cmds.append(f'PLAYMADE {cards[0][1]}{cards[0][0]}')
        cmds.append(f'SETHAND {dummy}: {mb_hand(q.get("dummy"), "dummy")}')
        cmds += [f'PLAYMADE {c[1]}{c[0]}' for c in cards[1:]]
    cmds.append('PLAY')
    answers = run_engine(cmds, q.get('board') or q.get('dealno'), 'lead' if not cards else 'play', p)
    for c, a in zip(cmds[:-1], answers[:-1]):
        if a != 'OK':
            raise RuntimeError(f'Micro Bridge refused {c!r}: {a}')
    a = answers[-1].strip()
    if len(a) != 2 or a[0] not in RANKS or a[1] not in 'SHDC':
        raise RuntimeError(f'Micro Bridge answered {a!r} to PLAY')
    return {'card': a[1] + a[0], 'model': 'MicroBridge', 'mbPlan': p['note']}


def reads_names():
    """Opponents' card names it has a pair of tables for."""
    return [n for e in CONF['opponents'] if installed(e['tables'][0]) and installed(e['tables'][1])
            for n in e['systems']]


def carding_names():
    """Card names whose carding it can set: its own systems', the opponents' and cardingCards'."""
    names = [k for k, v in PLAYS.items() if v.get('carding')]
    for e in CONF['opponents']:
        names += [n for n in e['systems'] if carding_by_card(n)]
    names += [n for n in CONF.get('cardingCards', {}) if carding_by_card(n)]
    return list(dict.fromkeys(names))


def root_info():
    version = open(VERSION_FILE).read().strip() if os.path.exists(VERSION_FILE) else 'unknown'
    return {
        'engine': 'MicroBridge', 'version': version, 'build': f'mbrobot (Free Pascal, i386-linux), level {LEVEL}',
        'playsSystems': list(PLAYS), 'readsSystems': reads_names(), 'cardings': carding_names(),
        'defaults': {'ourSystem': DEFAULT_SYSTEM},
        'stateless': True,
        'players': True, 'manualAlerts': False, 'dummyProgress': False, 'match': False,
        'cc': False, 'carding': False, 'samples': False, 'readings': False,
    }


class Handler(BaseHTTPRequestHandler):
    server_version = 'mbseat/1'

    def answer(self, status, body):
        data = json.dumps(body).encode()
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(data)))
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(data)

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Authorization')
        self.end_headers()

    def do_GET(self):
        url = urlsplit(self.path)
        q = {k: v[-1] for k, v in parse_qs(url.query, keep_blank_values=True).items()}
        t = time.time()
        try:
            if url.path in ('/', ''):
                body = root_info()
            elif url.path == '/bid':
                body = bid(q)
            elif url.path == '/lead':
                body = card(q, lead=True)
            elif url.path == '/play':
                body = card(q, lead=False)
            else:
                return self.answer(404, {'error': f'No such endpoint: {url.path}'})
            self.answer(200, body)
        except BadRequest as e:
            self.answer(400, {'error': str(e)})
        except Exception as e:
            self.answer(500, {'error': str(e)})
        finally:
            if url.path != '/':
                print(f'{time.strftime("%H:%M:%S")} {url.path} board={q.get("board", "")} seat={q.get("seat", "")} '
                      f'ctx={q.get("ctx", "")} played={len(q.get("played", "")) // 2} {time.time() - t:.2f}s',
                      file=sys.stderr, flush=True)

    def log_message(self, fmt, *args):
        pass


def merge_bidsys(tset):
    """One folder of links to every table for a tournament set: systems/bidsys, then the set's
    own bidsys/ (the maker's tables for that set), then MB_BIDSYS_EXTRA's folders.

    Each link has the file's name in upper case, which is how Micro Bridge opens them
    (ALERT.SAY); a Windows install may hold alert.SAY, and Linux names are case-sensitive."""
    merged = tempfile.mkdtemp(prefix=f'mb-bidsys-{tset}-')
    for d in [os.path.join(SYSDIR, 'bidsys'), os.path.join(SYSDIR, tset, 'bidsys')] + EXTRA:
        if not os.path.isdir(d):
            if d in EXTRA:
                sys.exit(f'mbseat: MB_BIDSYS_EXTRA folder {d} not found')
            continue
        for name in os.listdir(d):
            link = os.path.join(merged, name.upper())
            if os.path.lexists(link):
                os.remove(link)
            os.symlink(os.path.join(d, name), link)
    return merged


if __name__ == '__main__':
    if not os.access(EXE, os.X_OK):
        sys.exit(f'mbseat: {EXE} not found or not executable (MB_HOME={MB_HOME})')
    for tset in ['vsOtherRobot'] + [k for k in CONF['tournamentSets'] if k != 'comment']:
        BIDSYS[tset] = merge_bidsys(tset)
        for side in ('Micro_N.INI', 'Micro_E.INI'):
            if not os.path.exists(os.path.join(SYSDIR, 'ini', tset, side)):
                sys.exit(f'mbseat: {SYSDIR}/ini/{tset}/{side} not found')
    if not find_system(DEFAULT_SYSTEM):
        sys.exit(f'mbseat: MB_DEFAULT_SYSTEM {DEFAULT_SYSTEM} is not one of {", ".join(PLAYS)}')
    must = set(CONF['unknownOpponent']['tables'])
    for v in PLAYS.values():
        if v['tables'] != 'byOpponent':
            must |= set(v['tables'])
    for code in sorted(must):
        if not installed(code):
            sys.exit(f'mbseat: system {code} is not installed (no CONVEN.{code})')
    missing = [e['systems'][0] for e in CONF['opponents'] if not (installed(e['tables'][0]) and installed(e['tables'][1]))]
    print(f'mbseat: Micro Bridge on :{PORT}, level {LEVEL}, threads {THREADS}; plays {", ".join(PLAYS)} '
          f'(default {DEFAULT_SYSTEM}); reads {len(reads_names())} systems'
          + (f'; no tables for {", ".join(missing)}, read as an unknown robot' if missing else ''),
          file=sys.stderr, flush=True)
    ThreadingHTTPServer(('0.0.0.0', PORT), Handler).serve_forever()
