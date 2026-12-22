#!/bin/sh
# Build mbrobot (i386 Linux) from the Micro Bridge source.  build.sh <source> <work dir> <port dir>
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$1; OUT=$2; PORT=$3
sh "$HERE/build-tree.sh" "$SRC" "$OUT" "$PORT/stubs"
python3 -I "$HERE/gen-ptrinit.py" "$OUT"
cp "$PORT/mbrobot.pas" "$OUT/"
cd "$OUT"
# -Mdelphi: Delphi dialect.  -Rintel: Intel-syntax inline assembler, as Delphi's.
# -gl: line numbers in a crash backtrace.
fpc -Mdelphi -Rintel -gl -vewn -Fu. -Fi. -ombrobot mbrobot.pas > build.log 2>&1 || { grep -E 'Error|Fatal' build.log | head -40; exit 1; }
grep -E 'lines compiled|Linking' build.log
