"""Compare two mbtable.py outputs board by board: calls, alert texts and cards.

    python3 -I mbcompare.py a.jsonl b.jsonl
Exit 0 when every board common to both is identical.
"""
import json
import sys


def load(path):
    return {r['board']: r for r in map(json.loads, open(path, encoding='utf-8'))}


a, b = load(sys.argv[1]), load(sys.argv[2])
same = diff = 0
for n in sorted(set(a) & set(b)):
    x, y = a[n], b[n]
    if x['hands'] != y['hands']:
        print(f'board {n}: different deals -- not comparable')
        diff += 1
        continue
    problems = []
    for i, (p, q) in enumerate(zip(x['auction'], y['auction'])):
        if (p['call'], p['alert']) != (q['call'], q['alert']):
            problems.append(f'call {i + 1} ({p["seat"]}): {p["call"]} {p["alert"] or ""} | {q["call"]} {q["alert"] or ""}')
            break
    if not problems and len(x['auction']) != len(y['auction']):
        problems.append(f'auction length {len(x["auction"])} | {len(y["auction"])}')
    if not problems:
        for i, (p, q) in enumerate(zip(x['play'], y['play'])):
            if p['card'] != q['card']:
                problems.append(f'card {i + 1} (trick {i // 4 + 1}, {p["seat"]}): {p["card"]} | {q["card"]}')
                break
    if problems:
        diff += 1
        print(f'board {n}: DIFFERENT -- ' + '; '.join(problems))
    else:
        same += 1
        alerts = sum(1 for c in x['auction'] if c['alert'])
        print(f'board {n}: identical -- {x["contract"]}, {len(x["auction"])} calls ({alerts} alerted), {len(x["play"])} cards')
print(f'{same} identical, {diff} different')
sys.exit(1 if diff else 0)
