"""Patch the prepared Micro Bridge tree (flat, lowercase, UTF-8; prep.sh) for a headless FPC build.

    python3 -I patch-engine.py <build dir> <stubs dir> [--windows]

Every change is listed here, and each fails loudly if it no longer applies to the source, so
a new Micro Bridge release cannot be built with a patch silently skipped.

1. MBglob, the globals: the Windows/VCL units are replaced by mbvclstub's stand-in types.
2. asmModul, the engine: its two GUI calls (message loop, deal dialog label) do nothing.
3. The robot-mode units: Windows/VCL units dropped from `uses`, mbvclstub added.
4. MBoneHnd: PipeSend writes the answer to stdout; SocketSend does nothing.
5. MBinit, MButil: path separators '\\' become '/' (not with --windows).
6. The assembler routines that end with their own RET become `assembler; nostackframe`.
"""
import glob
import os
import re
import shutil
import sys

out, stubs = sys.argv[1], sys.argv[2]
windows = '--windows' in sys.argv[3:]


def edit(name, fn):
    p = os.path.join(out, name)
    s = open(p, encoding='utf-8').read()
    s2 = fn(s)
    if s2 == s:
        sys.exit(f'patch-engine: the patch for {name} no longer applies -- has the source changed?')
    open(p, 'w', encoding='utf-8').write(s2)


# 1. Globals: the VCL/Windows units are replaced by headless stand-in types.
edit('mbglob.pas', lambda s: re.sub(
    r'uses\s+Windows, SysUtils, Messages, Classes, Graphics, Controls,\s+Forms, Dialogs, Menus, StdCtrls, '
    r'ExtCtrls, Buttons, ScktComp, PipeObjs;',
    'uses\n  SysUtils, Classes, mbvclstub;', s))


# 2. Engine: no message loop, no deal dialog.
def modul(s):
    s = s.replace('Windows, SysUtils, Messages, Classes, Graphics, Controls, Forms,\n  MBglob, asmGlob, UnitDeal,',
                  'SysUtils, Classes,\n  MBglob, asmGlob,')
    s = re.sub(r'(procedure InvokeProcessMessage;\s*begin).*?\nend;',
               r'\1\n { headless: no message loop }\nend;', s, count=1, flags=re.S)
    s = re.sub(r'(procedure UpdateSatisfyLabel;).*?\nend;',
               r'\1\nbegin\n { headless: no deal dialog }\nend;', s, count=1, flags=re.S)
    return s


edit('asmmodul.pas', modul)
shutil.copy(os.path.join(stubs, 'mbvclstub.pas'), out)

# 3. Robot-mode units: the Windows/VCL units go; the headless stand-ins come in.
DROP = {'windows', 'messages', 'graphics', 'controls', 'forms', 'dialogs', 'menus', 'stdctrls',
        'extctrls', 'buttons', 'scktcomp', 'pipeobjs'}


def fix_uses(s):
    def repl(m):
        names = [n.strip() for n in m.group(1).replace('\n', ' ').split(',')]
        kept = [n for n in names if n and n.lower() not in DROP]
        if 'mbvclstub' not in [k.lower() for k in kept]:
            kept.insert(0, 'mbvclstub')
        return 'uses\n  ' + ', '.join(kept) + ';'
    return re.sub(r'\buses\b\s+([^;]*);', repl, s, flags=re.I)


for name in ('mbbid.pas', 'mbplay.pas', 'mbdisp.pas', 'mbinit.pas', 'mbonehnd.pas', 'mbutil.pas',
             'mbmese.pas', 'mbmesj.pas', 'mbmes3.pas'):
    edit(name, fix_uses)


# 4. The robot's answers go to stdout, one line each, instead of the named pipe.
#    Sockets (Table Manager, LAN) are not used by a headless robot.
def onehnd(text):
    head, s = re.split(r'(?m)^implementation\b', text, maxsplit=1)
    s = re.sub(r'(procedure SocketSend\(s: string\);).*?\nend;',
               r'\1\nbegin\n  { headless: no Table Manager or LAN socket }\nend;', s, count=1, flags=re.S)
    s = re.sub(r'(procedure PipeSend\(a: String\);).*?\nend;',
               r"""\1
begin
  { headless: the answer is one line on stdout }
  WriteLn(Output, a);
  Flush(Output);
  if PipeLogOpen=1  then   writeln(NetFile,'<S>'+a);
end;""", s, count=1, flags=re.S)
    return head + 'implementation' + s


edit('mbonehnd.pas', onehnd)


# 5. Paths: Windows '\' becomes '/' (folder names such as 'bidsys\', and the separator tests).
def paths(s):
    return re.sub(r"'([A-Za-z0-9_]*)\\'", r"'\1/'", s)


if not windows:
    edit('mbinit.pas', paths)
    edit('mbutil.pas', paths)

# 6. Assembler routines that return with their own RET. Delphi builds
#        procedure asm_X; begin asm ... RET end; end;
#    (no parameters, no locals) without a stack frame, so the RET is the routine's return.
#    FPC pushes EBP first, and the RET would then jump to the saved EBP (a crash at a stack
#    address). "assembler; nostackframe" is FPC's way to say "exactly the code written".
ROUTINE = re.compile(r'(?ms)^(procedure\s+asm_\w+\s*;)(\s*(?:\{[^}]*\}\s*)*)begin\s+asm\b(.*?)\bend\s*;\s*end\s*;')
converted = 0


def conv(m):
    global converted
    if not re.search(r'(?im)^\s*RET\b', re.sub(r'\{[^}]*\}', '', m.group(3))):
        return m.group(0)
    converted += 1
    return f'{m.group(1)} assembler; nostackframe;{m.group(2)}asm{m.group(3)}end;'


for p in sorted(glob.glob(os.path.join(out, 'asm*.pas'))):
    s = open(p, encoding='utf-8').read()
    s2 = ROUTINE.sub(conv, s)
    if s2 != s:
        open(p, 'w', encoding='utf-8').write(s2)
if converted == 0:
    sys.exit('patch-engine: no assembler routine ends with RET -- has the source changed?')
print(f'patch-engine: {converted} assembler routines made frameless')
