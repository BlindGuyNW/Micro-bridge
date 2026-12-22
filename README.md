# Micro-bridge — Micro Bridge on Linux, as a Seat Robot API

[Micro Bridge](https://www.jcbl.or.jp/home/enjoy/microbridge/tabid/1837/Default.aspx) is a bridge program by
Tomio and Yumiko Uchida. It won the World Computer Bridge Championship in 2019. On 2026-12-01 the Japan
Contract Bridge League (JCBL) published its source under the MIT licence on its Micro Bridge page,
[jcbl.or.jp](https://www.jcbl.or.jp/home/enjoy/microbridge/tabid/1837/Default.aspx) (in Japanese). The
source is for Windows: Delphi 2010 and 32-bit x86 assembler.

This repository builds Micro Bridge **for Linux from that source**, with the free Free Pascal compiler, and
serves it as a [Seat Robot API](https://brill.aalborgdata.dk/seat-api.html) robot (`GET /`, `/bid`, `/lead`,
`/play`). It can then play at any table that speaks the API, such as
[ABRA](https://github.com/ThorvaldAagaard/bridge-robot-arena). It also carries the bidding systems and
settings Micro Bridge plays in the robot matches on
[Brill Bridge Challenge](https://brill.aalborgdata.dk/), with a pair of tables for each robot it meets.

The Linux build makes the same calls and plays the same cards as the Windows `MBridge.exe` from JCBL's
zip, on every board compared (see [Verification](#verification)).

## Contents

- [Quick start](#quick-start)
- [Playing on ABRA](#playing-on-abra)
- [Systems and carding](#systems-and-carding)
- [Settings](#settings)
- [How it answers a request](#how-it-answers-a-request)
- [How the build works, step by step](#how-the-build-works-step-by-step)
- [The robot program, `mbrobot`](#the-robot-program-mbrobot)
- [Verification](#verification)
- [A new Micro Bridge release](#a-new-micro-bridge-release)
- [What is in this repository](#what-is-in-this-repository)
- [Limits](#limits)
- [Credits and licence](#credits-and-licence)

## Quick start

You need [Docker](https://docs.docker.com/get-docker/).

```sh
docker run -d --restart unless-stopped --name micro-bridge -p 8080:8080 ghcr.io/thorvaldaagaard/micro-bridge:latest
```

Ask it something. South holds ♠AJ432 ♥J9 ♦A83 ♣Q93; West dealt and passed, North opened 1NT, and East passed:

```sh
curl 'http://localhost:8080/bid?hand=AJ432.J9.A83.Q93&seat=S&dealer=W&vul=All&ctx=--1N--'
# {"bid": "2H", "alert": true, "explanation": "Jacoby transfer. 5+ !S", ...}
```

To build the image yourself instead: `git clone` this repository, then `docker build -t micro-bridge .` in it
(about a minute).

## Playing on ABRA

1. Start the container as above. Two rooms of a teams match can share one container, because each request is
   answered on its own.
2. In ABRA, open the page **Robots**, add Micro Bridge with the address `http://localhost:8080` (or the address
   of the machine it runs on), and press **Ask the robot**. ABRA reads the systems it plays and reads from
   `GET /`.
3. Choose its system on the form for a match: `MicroBridge` (its own card, the default), `Brill-21GF` or
   `GIB-BBO`. ABRA tells it the opponents' system and their names, and it picks the tables made for that
   robot by itself.

| | |
|---|---|
| Address in ABRA | `http://localhost:8080`, for both rooms |
| Systems | It tells ABRA which ones it plays and reads |
| Strength | `MB_PLAY_LEVEL`, 1 to 9; 8 by default. At 8 a call takes about 0.5 s, a card about 1 s, a board about a minute on an ordinary PC |
| Needs | An x86-64 machine (it runs under emulation on ARM), and about 100 MB of memory per robot thinking |

## Systems and carding

A Micro Bridge system is a **pair of tables**, made in its own editor (`Bsc.exe`, Windows). One table is for
Micro Bridge's side, the other for the opponents' side, because Micro Bridge needs to know how the opponents
bid too. The pairs are in [systems/](systems/), and [systems/systems.json](systems/systems.json) says which is
used when.

**What it plays** (`ourSystem`, in `GET /` as `playsSystems`):

| Name | Tables | What it is |
|---|---|---|
| `MicroBridge` (default) | by opponent, below | Its own WCBC card, with a pair made for the robot it meets |
| `Brill-21GF` | `BLL` / `BLL` | Brill's 2/1, as Micro Bridge's options can say it, on both sides |
| `GIB-BBO` | `GBO` / `GBO` | GIB's 2/1 as on BBO, on both sides |
| `MicroBridge-Sayc` | `SAY` / `SAY` | The SAYC sample system in JCBL's source |

**Whom it reads** (with its own card). The opponents are found by the system they play (`theirSystem`), or else
by the opponents' names when the table sends them:

| Opponent | Their system | Tables |
|---|---|---|
| WBridge5, Q-Plus | `WBridge5-Sayc`, `QPlus-21GF` | `MWB` / `WBM` (the maker's pair for WBridge5) |
| BRL | `BRL-Sayc` | `MBR` / `BRM` |
| Brill, BrilliaNN | `Brill-21GF` | `MBL` / `BLM` |
| GIB, BBO Ben, Bridge Baron, DownTwo, Creole, Rusty | `GIB-BBO`, `GIB-21GF`, `Creole`, `Rusty` | `MGB` / `GBM` |
| BBA | `BBA-21GF` | `MBA` / `BAM` |
| BEN | `BEN-21GF` | `MBE` / `BEM` |
| Lia | `LIA-21GF` | `MLI` / `LIM` |
| PowerShark | `Shark-Sayc` | `MSH` / `SHM` |
| Pidgin | `Pidgin` | `MPI` / `PIM` |
| Ray's Bridge Game | `Rays-Sayc` | `MRA` / `RAM` |
| RoboBridge | `Robo-Sayc` | `MRO` / `ROM` |
| Anyone else | | `MXX` / `XXM`, the maker's tables for an unknown robot |

The options each pair was built from are in [systems/built/](systems/built/), one file per table, made with the
questionnaire in [systems/built/questionnaire.txt](systems/built/questionnaire.txt).

**Carding.** Each side starts from the maker's tournament settings (`systems/ini/`). The opponents' leads and
signals are then set from their carding file in [systems/carding/](systems/carding/): `theirCarding` if the table
sends it, else the robot's own. As declarer, Micro Bridge believes only the signals those opponents give.
Micro Bridge's own side keeps the maker's carding unless `ourCarding` names another.

**Partner.** At a robot table Micro Bridge assumes that its partner is Micro Bridge. When the player names show a
partner with another name, it is told otherwise (`NetworkPlayerMode=1`, as the authors advise).

**Your own systems.** Make them in `Bsc.exe` on Windows. Then mount the folder and add a line for each system to
a copy of `systems.json`:

```sh
docker run -d -p 8080:8080 -v /path/to/bidsys:/extra:ro -e MB_BIDSYS_EXTRA=/extra micro-bridge
```

## Settings

All are environment variables, and all are optional.

| Variable | Default | Meaning |
|---|---|---|
| `MB_PLAY_LEVEL` | `8` | Play level, 1–9. 9 plays a little better and takes about three times as long |
| `MB_THREADS` | `4` | Threads for its simulations: 0, 1, 2, 4, 6, 8, 12 or 16. `-1` lets Micro Bridge choose by CPU count, which makes the answers depend on the machine |
| `MB_DEFAULT_SYSTEM` | `MicroBridge` | What it plays when a request names no `ourSystem` |
| `MB_WORKERS` | `2` | Robots thinking at once; further requests wait their turn |
| `MB_TIMEOUT_S` | `280` | Longest one robot may think |
| `MB_INI_SET` | | More `MB.INI` values, `Key=Value;Key=Value`, over everything else |
| `MB_BIDSYS_EXTRA` | | More folders of tables, `:`-separated (your own systems) |
| `MB_SYSTEMS_DIR` | `/opt/microbridge/systems` | Another systems folder: `systems.json`, `bidsys/`, `ini/`, `carding/` |
| `MB_LOG_DIR` | | A folder to write each request's commands and answers to |
| `MB_PORT` | `8080` | |

## How it answers a request

**Stateless, by replay.** Each request is answered by a **fresh** Micro Bridge in a scratch folder of its own,
with an `MB.INI` written for that request. The robot is set up for the seat asked, told the tables and its hand,
then told every call in `ctx` and every card in `played`, its own included. Dummy is shown after the opening lead.
Then it is asked for one call or card. Nothing is kept between requests. The same request always gets the same
answer, and seats never share what they know. Starting the robot and replaying a board takes about 0.4 s.

- **`/bid`** answers `bid` (`--`, `Db`, `Rd`, `1C` … `7N`), `alert` and `explanation`. The explanation is
  Micro Bridge's alert text, plus the ranges the call shows (for example `"Jacoby transfer. 5+ !S"` or
  `"20-21 HCP, 2-5 !S, 2-5 !H, 2-6 !D, 2-6 !C"`).
  `mbAlert`, `mbInfo` and `mbPlan` (the tables and carding used) carry the raw texts.
- **`/lead`** and **`/play`** answer `card`. Dummy's cards are asked of declarer.
- **The board-over `/play`** (52 cards, or a passed-out auction) answers `{"boardOver": true}`.
- **A bad request** answers 400 with `{"error": ...}`; a failing robot answers 500 with its message. It never
  makes up a call or a card.
- Every answer carries `Access-Control-Allow-Origin: *`, so a browser can call it.

## How the build works, step by step

The Windows program has two halves. The **engine** (`asm/`, about 90,000 lines) is 32-bit x86 assembler inside
Pascal procedures; it does the bidding, the card play and the Monte Carlo simulations. The **program** around it
(`MBridge/`) is a Delphi application with about 60 windows. In its **robot mode** a server sends it one command at
a time over a Windows named pipe (`vendor/MicroBridge_SourceCode/Robot/RobotInterface.txt`). The Linux build keeps
the engine and the units the robot mode uses, and replaces the windows and the pipe. The Dockerfile runs all the
steps below.

1. **Compiler.** Free Pascal 3.2.2 compiles Delphi's dialect (`-Mdelphi`) and its Intel-syntax assembler
   (`-Rintel`) for 32-bit Linux. Debian's i386 image has it as a package.
2. **Encoding.** The comments are Japanese, in Shift-JIS. There the second byte of a character can be `}`, which
   ends a Pascal comment early under Free Pascal. `build/prep.sh` converts every file to UTF-8.
3. **File names.** Windows ignores case, Linux does not. The source has `Mbmese.pas` where the code says
   `MBmesE`, and include paths such as `{$I ..\asm_T01\asmHgenp_T01}`. `prep.sh` finds each file ignoring
   case and writes the units into one flat folder in lower case. The tables are stored under upper-case names,
   which is how the code opens them (`ALERT.SAY`, where JCBL's zip holds `alert.SAY`).
4. **Without windows.** The engine and the robot-mode units are compiled from the source: `MBglob`, `MBinit`,
   `MBbid`, `MBplay`, `MBoneHnd`, `MButil`, `MBdisp` and the message units. `MBdisp` is mostly drawing, but it
   also stores the alert text of each call, so it is compiled too. Units that only draw, ask, play sounds,
   keep scores or play over a LAN are replaced by stand-ins with the same interface and empty bodies
   (`build/gen-stubs.py`). Windows controls, message boxes and memory calls get headless stand-ins
   (`port/stubs/mbvclstub.pas`). A message box writes to stderr and answers by itself. The about 170
   control pointers the main window would fill get a stand-in each (`build/gen-ptrinit.py`).
5. **The main program**, `port/mbrobot.pas`, starts the units as `MBridge.dpr` does, without windows. It then
   handles one command per line from stdin, following the Windows program's pipe handler (`Timer5Timer`) step for
   step.
6. **Patches** to JCBL's code (`build/patch-engine.py`), each one stopping the build if it no longer applies:
   - **Units:** the Windows units are dropped from `uses`, and the two GUI calls in the engine do nothing.
   - **Output and paths:** answers go to stdout, and `\` in paths becomes `/`.
   - **`RET`:** Delphi compiles `procedure asm_X; begin asm … RET end; end;` without a stack frame, so its own
     `RET` returns to the caller. Free Pascal pushes `EBP` first, and the `RET` would jump to the saved
     `EBP`. The 437 such routines become `assembler; nostackframe`.
7. **In `mbrobot.pas`:**
   - **Tables open read-only.** Pascal's default opens files read-write, which fails for the container's
     unprivileged user.
   - **`MB_BIN_DIR`** names the folder `MB.INI` is read from, so each request gets its own settings.

To build by hand, in a throwaway container:

```sh
docker run --rm -it -v "$PWD:/repo" i386/debian:bookworm-slim sh
apt-get update && apt-get install -y fp-compiler fp-units-base fp-units-rtl fp-units-fcl libc6-dev python3
sh /repo/build/build.sh /repo/vendor/MicroBridge_SourceCode /work /repo/port      # -> /work/mbrobot
```

## The robot program, `mbrobot`

`mbrobot stdio` speaks Micro Bridge's robot protocol (`RobotInterface.txt`) on stdin and stdout, one command and
one answer per line. It reads `MB.INI` beside it (it needs `RobotMode=1` in `[OneHand/Table Manager]`) and the
tables in `../bidsys`.

| Command | Answer |
|---|---|
| `SETROBOT SOUTH` (or `NORTH`, `EAST`, `WEST`) | `OK`: the seat it plays |
| `SETSCORING IMP` / `MP` | `OK` |
| `SETNSSYSTEM MXX`, `SETEWSYSTEM XXM` | `OK`: each side's table |
| `SETVULN NONE` / `NS` / `EW` / `ALL`, `SETDEALER WEST` | `OK` |
| `SETHAND S: S: AJ432  H: J9  D: A83  C: Q93` | `OK`: its hand. After the opening lead, dummy's hand |
| `BIDMADE 1N` | `OK`: a call at the table, its own included |
| `BID` | Its call: `P`, `X`, `XX`, `1C` … `7N`. An alerted call: `2H  ALERT:Jacoby transfer.` |
| `PLAYMADE 6H` | `OK`: a card played at the table |
| `PLAY` | Its card, rank then suit (`6H`, `TC`). As declarer it also plays dummy's cards |
| `NEW`, `QUIT` | `OK`: next board, or end |
| `BIDINFO` (this build only) | What its last call shows: `HCP=20-21,Total=20-24,C=2-6,D=2-6,H=2-5,S=2-5.` |

```sh
docker run --rm -i --user root --entrypoint python3 ghcr.io/thorvaldaagaard/micro-bridge -I \
  /opt/microbridge/test/mbtable.py linux /opt/microbridge/bin/mbrobot 1 --set PlayLevel=4
```

## Verification

The tools in [test/](test/):
- **`mbtable.py`** plays whole boards with four robots at one table, either the Linux `mbrobot` or the Windows
  `MBridge.exe` (over its named pipe), on the same seeded deals.
- **`seatplay.py`** plays the same boards against a Seat API server, one request per decision. `--repeat` asks
  every request twice.
- **`mbcompare.py`** compares two runs call by call and card by card.

Results (2026-12-22; `SAY` at all four seats, 4 threads, JCBL's `bin/MBridge.exe` as the Windows reference):

| Check | Result |
|---|---|
| Linux vs Windows, level 8, 12 boards | identical: every call, all alert texts (3), all 624 cards |
| Linux vs Windows, level 4, 2 boards (also inside the image) | identical |
| The server (stateless replay) vs a robot that played the whole board, level 8, 3 boards | identical; every request asked twice gave the same answer |
| The authors' sample log, deal 4 | the same `2H  ALERT:Jacoby transfer.` |
| Brill's conformance check `seat_robot_check.py`: plain, partner declares, given auction | all pass |
| The carding values for all 30 carding files vs the Windows launcher that set up Micro Bridge until now | identical |

```sh
# Windows reference (on Windows): JCBL's bin/MBridge.exe with an MB.INI beside it that has RobotMode=1,
# PipeLog=0, PlayLevel=8 and ThreadNumberSetting=4, and the tables in ../bidsys
python -I test/mbtable.py windows path/to/bin/MBridge.exe 12 --seed 7 --out win.jsonl
docker run --rm -v "$PWD:/out" --user root --entrypoint python3 micro-bridge -I /opt/microbridge/test/mbtable.py \
    linux /opt/microbridge/bin/mbrobot 12 --seed 7 --set PlayLevel=8 --set ThreadNumberSetting=4 --out /out/linux.jsonl
python -I test/mbcompare.py win.jsonl linux.jsonl
```

`mbtable.py` starts from the maker's tournament INI in `systems/ini` and the tables in `systems/bidsys`;
`--ini` and `--bidsys` choose others.

## A new Micro Bridge release

1. Download the new zip from [JCBL's Micro Bridge page](https://www.jcbl.or.jp/home/enjoy/microbridge/tabid/1837/Default.aspx).
2. Replace `vendor/MicroBridge_SourceCode` with the same folders from it: `asm`, `asm_T01` … `asm_T16`, the
   `.pas`/`.PAS` files, `MBridge.dpr` and `Mb.ini` of `MBridge`, `bidsys`, `LICENSE`, `readme.txt` and
   `Robot/RobotInterface.txt`. Leave out `.dcu` files and `__history` folders.
3. `docker build`. If code a patch changes has moved, `build/patch-engine.py` stops and names the unit.
4. Run the comparison above against the new `MBridge.exe`, then tag a release: `git tag v1.2.0 && git push --tags`
   publishes the image.

## What is in this repository

| Path | What it is |
|---|---|
| `vendor/MicroBridge_SourceCode/` | JCBL's source, unchanged: the parts the build needs (2026-12-01 release) |
| `systems/` | The tables (`bidsys/`, `vsWbridge/bidsys/`), the maker's tournament INIs (`ini/`), carding files, `systems.json`, and how each table was built (`built/`) |
| `build/` | The build scripts: `prep.sh`, `gen-stubs.py`, `patch-engine.py`, `gen-ptrinit.py`, `build.sh` |
| `port/` | `mbrobot.pas` (the robot on stdin/stdout) and the headless stand-ins |
| `server/mbseat.py` | The Seat API server (Python standard library only) |
| `test/` | The verification tools |
| `Dockerfile`, `.github/workflows/` | The image; a `v*` tag publishes it to `ghcr.io/thorvaldaagaard/micro-bridge` |

## Limits

- **x86 only.** The engine is 32-bit x86 assembler. The image is amd64; on ARM (Apple Silicon, Graviton) Docker
  runs it under emulation.
- **Tables for Meadowlark** are not made yet; it is read as an unknown robot.
- **No convention card endpoints** (`GET /cc`, `GET /carding`), and the opponents' explanations (`meanings`) are
  accepted but not read: Micro Bridge reads the opponents through its tables.

## Credits and licence

Micro Bridge is by **Tomio and Yumiko Uchida**, and is © 2026 Japan Contract Bridge League, Inc., under the MIT
licence ([vendor/MicroBridge_SourceCode/LICENSE](vendor/MicroBridge_SourceCode/LICENSE)). Its home is JCBL's
[Micro Bridge page](https://www.jcbl.or.jp/home/enjoy/microbridge/tabid/1837/Default.aspx). The tournament
tables and INIs in `systems/` (`MXX`/`XXM`, `MWB`/`WBM`, `ini/`) are the authors'.

The Linux port, the server, the other bidding systems and the carding files are by Thorvald Aagaard, made for
[Brill Bridge Challenge](https://brill.aalborgdata.dk/), and are under the MIT licence in [LICENSE](LICENSE).
