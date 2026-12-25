# To do

Ideas for the accessible game in [app/](app/README.md), mostly things the original Windows program can do.
The command line comes first. None of these should need changes to the engine.

## Next, in this order

### 1. Save boards and sessions
- [ ] Save every finished board: deal, auction, play and result
- [ ] Use PBN, so that other bridge programs can read the files
- [ ] Pick up the last session where it stopped, scores included
- [ ] List and look back at old boards

### 2. Load and choose boards
- [ ] Open a PBN file: `load file.pbn`
- [ ] Jump to any board: `board 7`
- [ ] Replay a saved board from the first call, or keep its auction and replay only the cards

### 3. Set up deals
- [ ] Deal to order: `deal south 15-17 balanced`
- [ ] Limits on points and suit lengths, for one hand or for a partnership
- [ ] Choose the dealer and the vulnerability
- [ ] Type in a whole deal by hand
- [ ] Set the contract and go straight to the play

### 4. A second table to compare with
- [ ] Computer players play the same board, with one in your seat
- [ ] Compare the two results in IMPs, and keep a running match score
- [ ] Show the other table's auction and play afterwards
- [ ] Decide when it plays: it takes time, especially at higher levels

## Later, maybe
- [ ] Claim and concede (for now, `finish` has the computer play out the hand)
- [ ] Read the original's `.HND` and `.rec` files; its download has about 1,000 hand and record files
- [ ] Pairs tournaments and 3-team matches
- [ ] Options for signals and bidding aggressiveness
- [ ] Choose which seat to sit in
- [ ] Shorter card lines in the command line: `East: QD`
- [ ] Hands laid out as a compass diagram at the end of a board
- [ ] Bring the new features to the window version too

## To check
- [ ] Compare the Windows engine's play with the original `MBridge.exe`
- [ ] Try the window version with JAWS
