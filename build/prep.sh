#!/bin/sh
# Copy Micro Bridge's engine and robot-mode units into a flat, lowercase, UTF-8 tree for FPC.
#     prep.sh <MicroBridge_SourceCode> <out dir>
# The source was written on Windows, where file names ignore case: the zip has MBMES3.PAS and
# Mbmese.pas, while the code says MBmes3 and MBmesE. Every file is looked up ignoring case and
# written in lower case, which is where FPC looks on Linux.
set -e
SRC=$1; OUT=$2
rm -rf "$OUT"; mkdir -p "$OUT"

copy() {   # copy <file>: convert one source file into $OUT
  n=$(basename "$1" | tr 'A-Z' 'a-z')
  # Shift-JIS (CP932) -> UTF-8: in CP932 the second byte of a Japanese character can be '}',
  # which would end a Pascal comment early under FPC (Delphi on a Japanese Windows knows CP932).
  iconv -f CP932 -t UTF-8 "$1" > "$OUT/$n.tmp"
  # CRLF -> LF; {$I ..\asm_T01\asmHgenp_T01} -> {$i asmhgenp_t01} (flat, lowercase tree).
  sed -e 's/\r$//' -e '/{\$I /{s#{\$I [^ }]*[\\/]#{\$I #;s/{\$I [^}]*}/\L&/}' "$OUT/$n.tmp" > "$OUT/$n"
  rm "$OUT/$n.tmp"
}

one() {    # one <dir> <name>: the file of that name, whatever its case
  f=$(find "$1" -maxdepth 1 -type f -iname "$2" | head -1)
  [ -n "$f" ] || { echo "prep.sh: $1/$2 not found" >&2; exit 1; }
  copy "$f"
}

# The engine: asm/ (single-threaded) and asm_T01..asm_T16 (one copy per Monte Carlo thread).
for f in "$SRC"/asm/*.pas "$SRC"/asm_T*/*.pas; do copy "$f"; done
for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16; do one "$SRC/MBridge" "UnitThread$i.pas"; done
# The robot-mode units of the Windows program, compiled unchanged apart from patch-engine.py.
for u in MBglob MBbid MBplay MBinit MBoneHnd MButil MBdisp MBmesE MBmesJ MBmes3; do one "$SRC/MBridge" "$u.pas"; done
