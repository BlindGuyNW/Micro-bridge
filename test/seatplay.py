"""Play whole boards against a Seat Robot API server, all four seats, as Brill's table would.

    python -I seatplay.py <url> <boards> [--seed N] [--first B] [--out file] [--repeat]

Same deals as mbtable.py (same seed, same board numbers), same output format, so the two can
be compared with mbcompare.py. --repeat asks every request twice and fails if the answers differ
(the Seat API's statelessness rule: the same position gives the same answer).
"""
import argparse
import json
import os
import random
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mbtable import SEATS, VULS, RANKS, deal, hand_text, nxt  # noqa: E402

VUL_API = {'NONE': 'None', 'NS': 'NS', 'EW': 'EW', 'ALL': 'All'}


def api_hand(cards):
    return '.'.join(''.join(c[1] for c in cards if c[0] == s) for s in 'SHDC')


def get(url, path, params, repeat):
    q = urllib.parse.urlencode(params)
    answers = []
    for _ in range(2 if repeat else 1):
        try:
            with urllib.request.urlopen(f'{url}{path}?{q}', timeout=330) as r:
                answers.append(json.load(r))
        except urllib.error.HTTPError as e:
            raise RuntimeError(f'{path}?{q} -> {e.code} {e.read().decode()}')
    if repeat and answers[0].get('bid', answers[0].get('card')) != answers[1].get('bid', answers[1].get('card')):
        raise RuntimeError(f'not repeatable: {path}?{q} -> {answers[0]} then {answers[1]}')
    return answers[0]


def play_board(url, b, hands, dealer, vul, repeat):
    base = {'dealer': dealer, 'vul': VUL_API[vul], 'board': str(b)}
    ctx, auction, seat = '', [], dealer
    while True:
        t = time.time()
        a = get(url, '/bid', dict(base, seat=seat, hand=api_hand(hands[seat]), ctx=ctx), repeat)
        tok = {'--': '--', 'P': '--', 'Pass': '--', 'X': 'Db', 'Db': 'Db', 'XX': 'Rd', 'Rd': 'Rd'}.get(a['bid'], a['bid'])
        ctx += tok
        call = {'--': 'P', 'Db': 'X', 'Rd': 'XX'}.get(tok, tok)
        alert = a.get('mbAlert', a.get('explanation')) if a.get('alert') else None
        auction.append({'seat': seat, 'call': call, 'alert': alert, 'explanation': a.get('explanation'),
                        's': round(time.time() - t, 2)})
        calls = [x['call'] for x in auction]
        bids = [i for i, c in enumerate(calls) if c not in ('P', 'X', 'XX')]
        if (bids and calls[-3:] == ['P'] * 3 and len(calls) > bids[-1] + 3) or (not bids and len(calls) == 4):
            break
        seat = nxt(seat)
    rec = {'board': b, 'dealer': dealer, 'vul': vul, 'hands': {s: hand_text(h) for s, h in hands.items()},
           'auction': auction, 'play': []}
    if not bids:
        rec['contract'] = 'passed out'
        get(url, '/play', dict(base, seat='N', hand=api_hand(hands['N']), ctx=ctx, played=''), False)
        return rec
    last = bids[-1]
    strain = calls[last][1]
    bidder = auction[last]['seat']
    declarer = next(x['seat'] for x in auction if x['call'] not in ('P', 'X', 'XX') and x['call'][1] == strain
                    and x['seat'] in (bidder, nxt(bidder, 2)))
    dummy = nxt(declarer, 2)
    after = calls[last + 1:]
    rec['contract'] = calls[last] + ('XX' if 'XX' in after else 'X' if 'X' in after else '') + ' by ' + declarer
    trump = None if strain == 'N' else strain
    played, leader = [], nxt(declarer)
    for trick in range(13):
        seat, cards = leader, []
        for k in range(4):
            asked = declarer if seat == dummy else seat
            p = dict(base, seat=asked, hand=api_hand(hands[asked]), ctx=ctx)
            t = time.time()
            if not played:
                a = get(url, '/lead', p, repeat)
            else:
                a = get(url, '/play', dict(p, played=''.join(played), dummy=api_hand(hands[dummy])), repeat)
            c = a['card']
            if c not in [x for x in hands[seat] if x not in played]:
                raise RuntimeError(f'board {b}: {asked} for {seat} played {c}, not held')
            played.append(c)
            rec['play'].append({'seat': seat, 'card': c[1] + c[0], 's': round(time.time() - t, 2)})
            cards.append((seat, c))
            seat = nxt(seat)
        led = cards[0][1][0]
        leader = max(cards, key=lambda sc: (2 if sc[1][0] == trump else 1 if sc[1][0] == led else 0,
                                            -RANKS.index(sc[1][1])))[0]
    get(url, '/play', dict(base, seat=declarer, hand=api_hand(hands[declarer]), ctx=ctx, played=''.join(played),
                           dummy=api_hand(hands[dummy])), False)
    return rec


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('url')
    ap.add_argument('boards', type=int)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--first', type=int, default=1)
    ap.add_argument('--out')
    ap.add_argument('--repeat', action='store_true')
    a = ap.parse_args()
    out = open(a.out, 'w') if a.out else sys.stdout
    for b in range(a.first, a.first + a.boards):
        rng = random.Random(a.seed * 100000 + b)
        hands = {s: [c[0] + c[1] for c in h] for s, h in deal(rng).items()}
        dealer = SEATS[(b - 1) % 4]
        vul = VULS[[0, 1, 2, 3, 1, 2, 3, 0, 2, 3, 0, 1, 3, 0, 1, 2][(b - 1) % 16]]
        t = time.time()
        rec = play_board(a.url.rstrip('/'), b, hands, dealer, vul, a.repeat)
        rec['seconds'] = round(time.time() - t, 1)
        out.write(json.dumps(rec) + '\n')
        out.flush()
        print(f'board {b}: {rec["contract"]}, {rec["seconds"]} s', file=sys.stderr)


if __name__ == '__main__':
    main()
