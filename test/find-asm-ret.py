"""List Micro Bridge routines whose assembler returns with its own RET.

    python3 -I find-asm-ret.py <build dir>

Delphi compiles `procedure X; begin asm ... RET end; end;` (no parameters, no locals)
without a stack frame, so the RET returns to the caller. FPC gives the same procedure a
frame (push ebp), and the RET then jumps to the saved EBP. Such routines must become
`assembler; nostackframe`. This lists each procedure with a RET, and whether its body
is one asm block (convertible) or mixes Pascal and assembler (needs a look).
"""
import glob
import os
import re
import sys

PROC = re.compile(r'^procedure\s+([\w.]+)\s*(\([^)]*\))?\s*;', re.M | re.I)
pure, mixed = [], []
for path in sorted(glob.glob(os.path.join(sys.argv[1], 'asm*.pas')) + glob.glob(os.path.join(sys.argv[1], 'unitthread*.pas'))):
    text = open(path, encoding='utf-8').read()
    heads = list(PROC.finditer(text))
    for i, h in enumerate(heads):
        body = text[h.end(): heads[i + 1].start() if i + 1 < len(heads) else len(text)]
        code = re.sub(r'\{[^}]*\}', '', body)
        if not re.search(r'(?im)^\s*RET\b', code):
            continue
        shape = re.match(r'\s*begin\s+asm\b.*?\bend\s*;\s*end\s*;\s*$', code, re.S | re.I)
        params = bool(h.group(2))
        where = f'{os.path.basename(path)}: {h.group(1)}{" (params)" if params else ""}'
        (pure if shape and not params else mixed).append(where)
print(f'one asm block, no parameters ({len(pure)}):')
print('  ' + '\n  '.join(pure))
print(f'other ({len(mixed)}):')
print('  ' + '\n  '.join(mixed))
