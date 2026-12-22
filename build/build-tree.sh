#!/bin/sh
# Make the FPC build tree from the Micro Bridge source: copy, patch, stub.
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
SRC=$1; OUT=$2; STUBS=$3
sh "$HERE/prep.sh" "$SRC" "$OUT"
python3 -I "$HERE/gen-stubs.py" "$SRC/MBridge" "$OUT" Mbsc.pas MBnet.pas Mbdebug.pas \
    UNITDCLS.PAS UNITINFO.PAS UnitOpld.pas UNITOPEN.PAS UnitLang.pas UNITFOP1.PAS UNITWAV.PAS
# Printers and Registry are named in uses clauses only; empty units satisfy them.
for u in printers registry; do printf 'unit %s;\n{$mode delphi}\ninterface\nimplementation\nend.\n' $u > "$OUT/$u.pas"; done
python3 -I "$HERE/patch-engine.py" "$OUT" "$STUBS"
