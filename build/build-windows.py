"""Build mbrobot.exe, the Micro Bridge engine, as a native Windows program.

    python build/build-windows.py [--fpc path\\to\\ppc386.exe]

The result is app/bin/mbrobot.exe. Without --fpc, Free Pascal 3.2.2 is downloaded (51 MB) and unpacked
into build/.tools; nothing is installed on the computer. The steps are those of build.sh, except that
paths keep their backslashes.
"""
import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import urllib.request
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
SRC = os.path.join(ROOT, 'vendor', 'MicroBridge_SourceCode')
TOOLS = os.path.join(HERE, '.tools')
WORK = os.path.join(HERE, '.work')
OUT = os.path.join(ROOT, 'app', 'bin')

FPC = ('https://downloads.freepascal.org/fpc/dist/3.2.2/i386-win32/fpc-3.2.2.i386-win32.exe',
       '7ec78b1790ecac7685f440b17f9e03865bc09846b7c068a9270c4d37704b5ac8')
INNOEXTRACT = ('https://constexpr.org/innoextract/files/innoextract-1.9-windows.zip',
               '6989342c9b026a00a72a38f23b62a8e6a22cc5de69805cf47d68ac2fec993065')
UNITS = 'MBglob MBbid MBplay MBinit MBoneHnd MButil MBdisp MBmesE MBmesJ MBmes3'.split()
STUBS = ('Mbsc.pas MBnet.pas Mbdebug.pas UNITDCLS.PAS UNITINFO.PAS UnitOpld.pas UNITOPEN.PAS UnitLang.pas '
         'UNITFOP1.PAS UNITWAV.PAS').split()


def download(source, name):
    url, sha256 = source
    path = os.path.join(TOOLS, name)
    if not os.path.exists(path):
        print(f'Downloading {url}', flush=True)
        with urllib.request.urlopen(url, timeout=60) as r, open(path + '.part', 'wb') as f:
            shutil.copyfileobj(r, f)
        os.replace(path + '.part', path)
    with open(path, 'rb') as f:
        if hashlib.file_digest(f, 'sha256').hexdigest() != sha256:
            os.remove(path)
            sys.exit(f'{name}: the download is damaged or has changed; it was removed. Try again.')
    return path


def get_compiler():
    compiler = os.path.join(TOOLS, 'fpc', 'app', 'bin', 'i386-win32', 'ppc386.exe')
    if not os.path.exists(compiler):
        os.makedirs(TOOLS, exist_ok=True)
        with zipfile.ZipFile(download(INNOEXTRACT, 'innoextract.zip')) as z:
            z.extractall(os.path.join(TOOLS, 'innoextract'))
        setup = download(FPC, 'fpc-setup.exe')
        print('Unpacking Free Pascal', flush=True)
        part = os.path.join(TOOLS, 'fpc.part')
        shutil.rmtree(part, ignore_errors=True)
        subprocess.run([os.path.join(TOOLS, 'innoextract', 'innoextract.exe'), '-s', '-d', part, setup], check=True)
        os.replace(part, os.path.join(TOOLS, 'fpc'))
    return compiler


def prepare():
    """prep.sh: every source file in one flat folder, in lower case and UTF-8."""
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK)
    mbridge = os.path.join(SRC, 'MBridge')
    by_name = {f.lower(): os.path.join(mbridge, f) for f in os.listdir(mbridge)}
    files = [os.path.join(SRC, d, f) for d in sorted(os.listdir(SRC)) if re.fullmatch(r'asm(_T\d\d)?', d)
             for f in sorted(os.listdir(os.path.join(SRC, d))) if f.lower().endswith('.pas')]
    files += [by_name[f'unitthread{i:02}.pas'] for i in range(1, 17)]
    files += [by_name[u.lower() + '.pas'] for u in UNITS]
    for path in files:
        with open(path, encoding='cp932', newline='') as f:
            text = f.read().replace('\r\n', '\n')
        text = re.sub(r'\{\$I [^ }\n]*[\\/]', '{$I ', text)
        text = re.sub(r'\{\$I [^}\n]*\}', lambda m: m.group(0).lower(), text)
        with open(os.path.join(WORK, os.path.basename(path).lower()), 'w', encoding='utf-8', newline='\n') as f:
            f.write(text)


def edit(name, pattern, replacement, expected):
    path = os.path.join(WORK, name)
    with open(path, encoding='utf-8') as f:
        text, n = re.subn(pattern, replacement, f.read())
    if n != expected:
        sys.exit(f'{name}: expected {expected} places to change, found {n} -- has the source changed?')
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)


def limit_threads():
    """At most 4 threads, and no caches for threads 5 to 16. Each thread's are 78 MB of static data, which Windows,
    unlike Linux, sets aside whether used or not: 1.3 GB for every robot at the table."""
    for i in range(5, 17):
        edit(f'asmvar_t{i:02}.pas', r'(BUF\w+\s*:\s*array\[0\.\.)65535,', r'\g<1>0,', 18)
    edit('mbinit.pas', r'(\b(?:CL_)?ThreadNumberSetting<>)(6|8|12|16)\)', r'\g<1>4)', 8)
    edit('mbinit.pas', r'(\b(?:CL_)?ThreadNumber:=)(6|8|12|16);', r'\g<1>4;', 8)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--fpc', help='ppc386.exe of an installed Free Pascal 3.2.2 (default: download it)')
    compiler = os.path.abspath(ap.parse_args().fpc or get_compiler())

    def script(name, *args):
        subprocess.run([sys.executable, '-I', os.path.join(HERE, name), *args], check=True)
    print('Preparing the source', flush=True)
    prepare()
    stubs = os.path.join(ROOT, 'port', 'stubs')
    script('gen-stubs.py', os.path.join(SRC, 'MBridge'), WORK, *STUBS)
    for u in ('printers', 'registry'):
        with open(os.path.join(WORK, u + '.pas'), 'w') as f:
            f.write(f'unit {u};\n{{$mode delphi}}\ninterface\nimplementation\nend.\n')
    script('patch-engine.py', WORK, stubs, '--windows')
    script('gen-ptrinit.py', WORK)
    limit_threads()
    shutil.copy(os.path.join(ROOT, 'port', 'mbrobot.pas'), WORK)

    print('Compiling (about 20 seconds)', flush=True)
    bin_dir = os.path.dirname(compiler)
    units = os.path.join(os.path.dirname(os.path.dirname(bin_dir)), 'units', 'i386-win32', '*')
    r = subprocess.run([compiler, '-n', '-Mdelphi', '-Rintel', '-Xs', '-vewn', '-Fu' + units, '-FD' + bin_dir,
                        '-Fu.', '-Fi.', '-ombrobot.exe', 'mbrobot.pas'],
                       cwd=WORK, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    log = r.stdout.decode('utf-8', 'replace')
    if r.returncode:
        print('\n'.join([x for x in log.splitlines() if 'Error' in x or 'Fatal' in x][:40]) or log[-2000:])
        sys.exit('The build failed.')
    os.makedirs(OUT, exist_ok=True)
    shutil.copy(os.path.join(WORK, 'mbrobot.exe'), OUT)
    print('Built', os.path.join(OUT, 'mbrobot.exe'))


if __name__ == '__main__':
    main()
