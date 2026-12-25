# Micro Bridge for screen readers

Play bridge against Micro Bridge from the keyboard, with NVDA, JAWS or another screen reader. You sit South; the
computer plays your partner and both opponents. It runs on Windows by itself: no Docker, no server, no internet
after the first start.

## Start it

You need [Python](https://www.python.org/downloads/) 3.11 or later. Run `play-bridge.cmd` in the folder above this
one. The first start downloads the Python packages and, unless `app\bin\mbrobot.exe` is already there, the Free
Pascal compiler (51 MB), and builds the engine. Nothing is installed outside this folder.

Press Control+N for each new deal, and **F1 for all the keys**.

## At a command prompt instead

Run `play-bridge-cli.cmd`. It plays the same game as plain lines of text, which the screen reader reads from the
terminal itself, and it needs no Python packages. Type a call (`1n`, `p`, `x`) or a card (`sa` or `as`), and `?` for
all commands. Hands are shown as newspapers print them:

    Your hand, 15 points
    S: K Q 9 7
    H: Q 9
    D: A K 5 4
    C: J 7 5

`2h?` tells what a bid would mean before you make it. `system` lists chapters about the bidding system you play and
`system 4` reads one; `card` does the same for its convention card. Both programs share their settings.

## How it works for a screen reader

- Calls, your hand, dummy, the auction and the log are ordinary Windows list boxes. Tab moves between them.
- Focus moves to the right list when it's your turn, unless you're reading the auction or the log.
- Everything that happens is spoken through your screen reader and kept in the log.
- Single keys read things without moving the focus: H your hand, D dummy, T the trick, C the contract, and so on.
- M tells what the selected call would mean before you make it. E tells what the others' calls meant. I gives a hint.

## Settings (Control+comma)

- **Playing strength**, 1 to 9. At 4 most cards take under a second and a hard one about 5; at 8 and 9 a hard card
  can take 15 seconds or more.
- **Bidding system**: Standard American (SAYC, described in [docs/sayc](../docs/sayc/)) or two over one game forcing.
  All four players use it.
- **Play the hand for partner**: when partner is declarer, you play the hand instead of watching as dummy.

## Limits

- No claiming. Control+F has the computer play out the rest of the hand, your cards included.
- Each robot sets aside 400 MB of memory, though it uses about 90, and there are up to four.
- Deals and scores aren't kept after you close the program.
- The score is the plain total of duplicate scores; there is no other table to compare with.

## The code

| File | What it does |
|---|---|
| `bridge.py` | The rules: legal calls and cards, tricks, scores |
| `engine.py` | Talks to `mbrobot.exe`, one process per seat |
| `session.py` | A game in progress: turns, undo, hints. Robots think on their own thread |
| `systemtext.py` | The bidding system's summary and convention card, as plain lines |
| `text.py` | What the game says, in words, and the settings |
| `main.py` | The window, keys and speech |
| `cli.py` | The command prompt |
| `test_app.py` | `cd app`, then `.venv\Scripts\python -m unittest` |

`python build\build-windows.py` builds the engine again.
