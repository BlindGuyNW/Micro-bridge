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

**To play bridge yourself**, on Windows and with a screen reader if you use one, see [app/](app/README.md).

## Contents

- [Quick start](#quick-start)
- [Playing on ABRA](#playing-on-abra)
- [Systems and carding](#systems-and-carding)
- [Guides from the author](#guides-from-the-author)
- [Playing your robot against Micro Bridge](#playing-your-robot-against-micro-bridge)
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
| Strength | `MB_PLAY_LEVEL`, 1 to 9; 9 by default. At 8 a call takes about 0.5 s, a card about 1 s, a board about a minute on an ordinary PC; 9 takes about three times as long |
| Needs | An x86-64 machine (it runs under emulation on ARM), and about 100 MB of memory per robot thinking |

## Systems and carding

A Micro Bridge system is a **pair of tables**, made in its own editor (`Bsc.exe`, Windows). One table is for
Micro Bridge's side, the other for the opponents' side, because Micro Bridge needs to know how the opponents
bid too. The pairs are in [systems/](systems/), and [systems/systems.json](systems/systems.json) says which is
used when.

**What it plays** (`ourSystem`, in `GET /` as `playsSystems`):

| Name | Tables | What it is |
|---|---|---|
| `MicroBridge` (default) | by opponent, below | Its own WCBC card (`MXX`), with a pair made for the robot it meets |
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
| Any other 2/1 robot | `21GF` | `MBA` / `BAM` (`21GF` is a copy of BBA's card) |
| Any other SAYC robot | `SAYC` | `MSA` / `SAM` |
| Anyone else | | `MXX` / `XXM`, the maker's tables for an unknown robot |

Micro Bridge bids its own card, the authors' `MXX`, in every pair. The first table of a pair is `MXX` with that
opponent's defence and overcalls, the second is `XXM` with that opponent's bidding. The exception is the
authors' own pair for WBridge5: in `MWB` Micro Bridge also opens the major first with 4-4, needs a good 12 HCP
for a balanced opening, and answers 1430 to Roman Key Card Blackwood.

The options each pair was built from are in [systems/built/](systems/built/), one file per table, made with the
questionnaire in [systems/built/questionnaire.txt](systems/built/questionnaire.txt). `GBO` has no file of its
own: its tables are the same as `BLL`'s, so `BLL.txt` describes both.

**Carding.** Each side starts from the maker's tournament settings (`systems/ini/`). The opponents' leads and
signals are then set from their carding file in [systems/carding/](systems/carding/): `theirCarding` if the table
sends it, else the robot's own. `cardings` in `GET /` lists the names it knows; more can be added under
`cardingCards` in `systems.json`. As declarer, Micro Bridge believes only the signals those opponents give.
Micro Bridge's own side keeps the maker's carding unless `ourCarding` names another.

**Partner.** At a robot table Micro Bridge assumes that its partner is Micro Bridge. When the player names show a
partner with another name, it is told otherwise (`NetworkPlayerMode=1`, as the authors advise).

## Guides from the author

Two guides in English by Tomio Uchida, for the Windows program, which is free from
[JCBL's Micro Bridge page](https://www.jcbl.or.jp/home/enjoy/microbridge/tabid/1837/Default.aspx).

**[Setup and run Micro Bridge](docs/setup-and-run-micro-bridge.pdf)** (PDF): how to install it, play a first match, and
change the bidding system, the signals and the playing level.

**SAYC in Micro Bridge**: a book on Standard American Yellow Card as Micro Bridge plays it. Robot authors can read here
what its SAYC calls mean (`MicroBridge-Sayc`).

1. [Introduction](docs/sayc/sayc-01-introduction.pdf)
2. [Scoring and Basic Strategy](docs/sayc/sayc-02-scoring-and-basic-strategy.pdf)
3. [Basic Card Play Agreements](docs/sayc/sayc-03-basic-card-play-agreements.pdf)
4. [Opening Bids](docs/sayc/sayc-04-opening-bids.pdf)
5. [Structure of Limit Bids](docs/sayc/sayc-05-structure-of-limit-bids.pdf)
6. [After a 1NT Opening](docs/sayc/sayc-06-after-a-1nt-opening.pdf)
7. [After Strong Openings (2NT, 3NT, and 2C)](docs/sayc/sayc-07-after-strong-openings-2nt-3nt-and-2c.pdf)
8. [Responses to a One-level Suit Opening](docs/sayc/sayc-08-responses-to-a-one-level-suit-opening.pdf)
9. [Opener's and Responder's Rebids](docs/sayc/sayc-09-openers-and-responders-rebids.pdf)
10. [Jacoby 2NT](docs/sayc/sayc-10-jacoby-2nt.pdf)
11. [After Weak Twos and Preemptive Openings](docs/sayc/sayc-11-after-weak-twos-and-preemptive-openings.pdf)
12. [Competitive Bidding and the Law of Total Tricks](docs/sayc/sayc-12-competitive-bidding-and-the-law-of-total-tricks.pdf)
13. [Overcalls and Doubles](docs/sayc/sayc-13-overcalls-and-doubles.pdf)
14. [Responder's bids after an Opponent's Intervention](docs/sayc/sayc-14-responders-bids-after-an-opponents-intervention.pdf)
15. [Responses to an Overcall and a Takeout Double](docs/sayc/sayc-15-responses-to-an-overcall-and-a-takeout-double.pdf)
16. [Other Situations](docs/sayc/sayc-16-other-situations.pdf)

[The whole book with its practice hands](docs/sayc/sayc-in-micro-bridge.zip) (zip): copy the 14 `.rec` files into the
`MyHands` folder of Micro Bridge, then choose *New Session > Play Hand Records* to bid and play them.

## Playing your robot against Micro Bridge

For authors of other robots. Your robot needs to speak the
[Seat Robot API](https://brill.aalborgdata.dk/seat-api.html), or play at a table that does. Start Micro Bridge as in
the [Quick start](#quick-start), and add both robots to a table such as
[ABRA](https://github.com/ThorvaldAagaard/bridge-robot-arena).

Micro Bridge reads your robot's calls through a pair of tables, chosen by the name of your system in
`theirSystem`. Start with the first of these that fits:

| Your robot | What to do |
|---|---|
| Is in the table under [Systems and carding](#systems-and-carding) | Nothing: send its system name |
| Plays 2/1 game forcing | Send `theirSystem=21GF` |
| Plays Standard American | Send `theirSystem=SAYC` |
| Plays 2/1 as GIB does on BBO | Send `theirSystem=GIB-BBO` |
| Plays French standard | Send `theirSystem=SEF` |
| Should be known by its own name | [Add a line](#add-an-opponent) to `systems.json` |
| Plays something else (Acol, Precision, Polish ...) | Play now, as an unknown robot, or [make tables](#make-your-own-tables) for it |

`mbPlan` in every answer tells which tables and carding were used, for example
`"MicroBridge: MBA/BAM for 21GF, their carding BBA"`. For quick test matches, `-e MB_PLAY_LEVEL=4` answers much
faster than the default level 9.

### Add an opponent

No new image is needed: edit a copy of `systems.json` and mount it.

1. Get the file:

   ```sh
   docker run --rm --entrypoint cat ghcr.io/thorvaldaagaard/micro-bridge \
       /opt/microbridge/systems/systems.json > systems.json
   ```

2. Add a line under `opponents`, with the tables of the robot most like yours:

   ```json
   { "systems": ["MyRobot-21GF"], "robots": ["MyRobot"], "tables": ["MBA", "BAM"], "carding": "BBA" },
   ```

   `systems` holds the names sent as `theirSystem`. `robots` holds player names, used when no known system is sent.
   `carding`, which may be left out, is a file in [systems/carding/](systems/carding/) without `.json`: your
   leads and signals.

3. Start the server with it:

   ```sh
   docker run -d -p 8080:8080 \
       -v "$PWD/systems.json:/opt/microbridge/systems/systems.json:ro" \
       ghcr.io/thorvaldaagaard/micro-bridge
   ```

4. Check that `curl http://localhost:8080/` lists your name in `readsSystems`.

If your leads or signals fit none of the files, copy the nearest one, change it, and mount it too:
`-v "$PWD/MyRobot.json:/opt/microbridge/systems/carding/MyRobot.json:ro"`. Set `system` in it to your system's name.

### Make your own tables

Tables are made in `Bsc.exe`, Micro Bridge's Bidding System Manager, on Windows. A pair for an opponent is:

- **the first table**: a copy of `MXX`, with only the two tabs *Opponents' Defensive Bids* and *Opponents'
  Overcalls* changed to what your robot does;
- **the second table**: a copy of `XXM`, with all the other tabs changed to how your robot bids.

`MXX` and `XXM` are in [systems/bidsys/](systems/bidsys/): put their files in Micro Bridge's own `bidsys` folder
to open them there. Give each new table a three-letter name of its own, which becomes the extension of its files.
Put all files of both tables in one folder, name the pair in `tables` in `systems.json`, and mount both:

```sh
docker run -d -p 8080:8080 \
    -v "$PWD/systems.json:/opt/microbridge/systems/systems.json:ro" \
    -v "$PWD/bidsys:/extra:ro" -e MB_BIDSYS_EXTRA=/extra \
    ghcr.io/thorvaldaagaard/micro-bridge
```

If the tables are not found, the opponent is read as an unknown robot, and `docker logs` says so at the start.

**A system for Micro Bridge itself to play** goes under `plays` instead, and is chosen with `ourSystem`:

```json
"My-System": { "tables": ["ABC", "ABC"], "about": "What it is" },
```

The server does not start if the tables of a system under `plays` are missing.

Made a line, a carding file or a pair for your robot? A pull request or an issue with it is welcome, so that it
is built in for everyone.

## Settings

All are environment variables, and all are optional.

| Variable | Default | Meaning |
|---|---|---|
| `MB_PLAY_LEVEL` | `9` | Play level, 1–9. 9 is the authors' tournament setting; 8 plays a little weaker and is about three times as fast |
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
  Micro Bridge itself leaves some artificial calls unalerted: Stayman, a strong 2♣ opening, the unusual 2NT and
  some cue bids and answers to 4NT. The server alerts those too, judging by the lengths the call shows.
  `mbAlert`, `mbInfo` and `mbPlan` (the tables and carding used) carry the raw texts; `mbAlert` is empty when the
  alert is the server's.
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
   (`-Rintel`) for 32-bit Linux. Debian has it as an i386 package, which the Dockerfile installs in an
   ordinary amd64 image.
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

To compare the server with `mbtable.py`, both must play the same systems and settings. `mbtable.py` plays `SAY`
and gives all four seats `Micro_N.INI`. The server plays its own card unless told otherwise, and gives East-West
`Micro_E.INI`, whose carding differs, so a few cards differ too. Use a copy of `systems/` with `Micro_N.INI` in
both places:

```sh
cp -r systems /tmp/systems-n
cp /tmp/systems-n/ini/vsOtherRobot/Micro_N.INI /tmp/systems-n/ini/vsOtherRobot/Micro_E.INI
docker run -d -p 8080:8080 -v /tmp/systems-n:/systems:ro -e MB_SYSTEMS_DIR=/systems \
    -e MB_DEFAULT_SYSTEM=MicroBridge-Sayc micro-bridge
python -I test/seatplay.py http://localhost:8080 3 --seed 7 --repeat --out server.jsonl
python -I test/mbcompare.py linux.jsonl server.jsonl
```

## A new Micro Bridge release

1. Download the new zip from [JCBL's Micro Bridge page](https://www.jcbl.or.jp/home/enjoy/microbridge/tabid/1837/Default.aspx).
2. Replace `vendor/MicroBridge_SourceCode` with the same folders from it: `asm`, `asm_T01` … `asm_T16`, the
   `.pas`/`.PAS` files, `MBridge.dpr` and `Mb.ini` of `MBridge`, `bidsys`, `LICENSE`, `readme.txt` and
   `Robot/RobotInterface.txt`. Leave out `.dcu` files and `__history` folders.
3. `docker build`. If code a patch changes has moved, `build/patch-engine.py` stops and names the unit.
4. Run the comparison above against the new `MBridge.exe`, then tag a release: `git tag v15.0.0 && git push origin v15.0.0`
   publishes the image.

The first number of a version is Micro Bridge's own: 14.x.y is Micro Bridge 14. The other two count the changes made
here.

## What is in this repository

| Path | What it is |
|---|---|
| `vendor/MicroBridge_SourceCode/` | JCBL's source, unchanged: the parts the build needs (2026-12-01 release) |
| `systems/` | The tables (`bidsys/`, `vsWbridge/bidsys/`), the maker's tournament INIs (`ini/`), carding files, `systems.json`, and how each table was built (`built/`) |
| `build/` | The build scripts: `prep.sh`, `gen-stubs.py`, `patch-engine.py`, `gen-ptrinit.py`, `build.sh` |
| `port/` | `mbrobot.pas` (the robot on stdin/stdout) and the headless stand-ins |
| `server/mbseat.py` | The Seat API server (Python standard library only) |
| `test/` | The verification tools |
| `docs/` | Tomio Uchida's guides to Micro Bridge, in English |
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
tables and INIs in `systems/` (`MXX`/`XXM`, `MWB`/`WBM`, `ini/`) are the authors'. The guides in `docs/` are by
Tomio Uchida.

The Linux port, the server, the other bidding systems and the carding files are by Thorvald Aagaard, made for
[Brill Bridge Challenge](https://brill.aalborgdata.dk/), and are under the MIT licence in [LICENSE](LICENSE).
