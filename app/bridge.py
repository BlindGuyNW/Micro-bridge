"""The rules of bridge: deals, legal calls and cards, tricks and scores. No engine and no screen here.

Calls and cards are written as Micro Bridge writes them: 'P', 'X', 'XX', '1C' ... '7N', and 'AS', 'TD'.
"""
import random

SEATS = 'NESW'                      # clockwise
SEAT_NAMES = {'N': 'North', 'E': 'East', 'S': 'South', 'W': 'West'}
SUITS = 'SHDC'                      # the order a hand is shown in
RANKS = 'AKQJT98765432'
STRAINS = 'CDHSN'                   # lowest first
VULS = ['NONE', 'NS', 'EW', 'ALL', 'NS', 'EW', 'ALL', 'NONE', 'EW', 'ALL', 'NONE', 'NS', 'ALL', 'NONE', 'NS', 'EW']
BIDS = [f'{level}{strain}' for level in range(1, 8) for strain in STRAINS]

SUIT_NAMES = {'S': 'spades', 'H': 'hearts', 'D': 'diamonds', 'C': 'clubs', 'N': 'notrump'}
RANK_NAMES = {'A': 'ace', 'K': 'king', 'Q': 'queen', 'J': 'jack', 'T': '10'}


def seat_after(seat, k=1):
    return SEATS[(SEATS.index(seat) + k) % 4]


def side_of(seat):
    return 'NS' if seat in 'NS' else 'EW'


def rank_text(rank):
    return RANK_NAMES.get(rank, rank)


def card_text(card):
    return f'{rank_text(card[0])} of {SUIT_NAMES[card[1]]}'


def call_text(call):
    if call in ('P', 'X', 'XX'):
        return {'P': 'pass', 'X': 'double', 'XX': 'redouble'}[call]
    name = SUIT_NAMES[call[1]]
    return f'{call[0]} {name[:-1] if call[0] == "1" and call[1] != "N" else name}'


def suit_text(cards, suit):
    held = [rank_text(c[0]) for c in cards if c[1] == suit]
    return f'{SUIT_NAMES[suit]}: {", ".join(held) or "none"}'


def hand_text(cards):
    return '. '.join(suit_text(cards, s) for s in SUITS) + '.'


def hcp(cards):
    return sum({'A': 4, 'K': 3, 'Q': 2, 'J': 1}.get(c[0], 0) for c in cards)


def sort_cards(cards):
    return sorted(cards, key=lambda c: (SUITS.index(c[1]), RANKS.index(c[0])))


def duplicate_score(level, strain, doubled, vulnerable, tricks):
    """Declarer's score for a contract and the tricks declarer took. doubled: '', 'X' or 'XX'."""
    over = tricks - (level + 6)
    if over < 0:
        down = -over
        if not doubled:
            return -down * (100 if vulnerable else 50)
        points = 200 + 300 * (down - 1) if vulnerable else [100, 300, 500][min(down, 3) - 1] + 300 * max(0, down - 3)
        return -points * (2 if doubled == 'XX' else 1)
    factor = {'': 1, 'X': 2, 'XX': 4}[doubled]
    per_trick = 20 if strain in 'CD' else 30
    trick_points = (per_trick * level + (10 if strain == 'N' else 0)) * factor
    score = trick_points + (50 if trick_points < 100 else 500 if vulnerable else 300)
    if level == 6:
        score += 750 if vulnerable else 500
    if level == 7:
        score += 1500 if vulnerable else 1000
    if doubled:
        score += 25 * factor + over * (100 if vulnerable else 50) * factor
    else:
        score += over * per_trick
    return score


class Board:
    """One deal: the cards dealt, the auction and the play so far. Everything else is worked out from those."""

    def __init__(self, number, hands=None, rng=None):
        self.number = number
        self.dealer = SEATS[(number - 1) % 4]
        self.vul = VULS[(number - 1) % 16]
        if hands is None:
            deck = [r + s for s in SUITS for r in RANKS]
            (rng or random.SystemRandom()).shuffle(deck)
            hands = {seat: deck[i * 13:(i + 1) * 13] for i, seat in enumerate(SEATS)}
        self.hands = {seat: sort_cards(cards) for seat, cards in hands.items()}
        self.calls = []
        self.cards = []             # in the order played

    def vulnerable(self, seat):
        return self.vul == 'ALL' or self.vul == side_of(seat)

    # ---- the auction ----

    def last_bid(self):
        """Index of the last call that names a contract, or None."""
        return next((i for i in reversed(range(len(self.calls))) if self.calls[i] not in ('P', 'X', 'XX')), None)

    @property
    def auction_over(self):
        if self.last_bid() is None:
            return len(self.calls) == 4
        return self.calls[-3:] == ['P'] * 3

    @property
    def passed_out(self):
        return self.auction_over and self.last_bid() is None

    def caller(self, index):
        return seat_after(self.dealer, index)

    def doubled(self):
        """'', 'X' or 'XX': the state of the last bid."""
        i = self.last_bid()
        after = [] if i is None else self.calls[i + 1:]
        return 'XX' if 'XX' in after else 'X' if 'X' in after else ''

    def legal_calls(self):
        if self.auction_over:
            return []
        last = self.last_bid()
        legal = ['P']
        if last is not None:
            theirs = side_of(self.caller(last)) != side_of(self.caller(len(self.calls)))
            if theirs and self.doubled() == '':
                legal.append('X')
            if not theirs and self.doubled() == 'X':
                legal.append('XX')
        return legal + BIDS[0 if last is None else BIDS.index(self.calls[last]) + 1:]

    @property
    def contract(self):
        """(level, strain, doubled, declarer) once the auction is over, else None."""
        last = self.last_bid()
        if not self.auction_over or last is None:
            return None
        call, side = self.calls[last], side_of(self.caller(last))
        declarer = next(self.caller(i) for i, c in enumerate(self.calls)
                        if c not in ('P', 'X', 'XX') and c[1] == call[1] and side_of(self.caller(i)) == side)
        return int(call[0]), call[1], self.doubled(), declarer

    @property
    def declarer(self):
        return self.contract[3] if self.contract else None

    @property
    def dummy(self):
        return seat_after(self.contract[3], 2) if self.contract else None

    @property
    def dummy_shown(self):
        return bool(self.cards)

    # ---- the play ----

    def tricks(self):
        """Every trick begun: ([(seat, card), ...], winner or None while it is unfinished)."""
        if not self.contract:
            return []
        trump, leader, out = self.contract[1], seat_after(self.declarer), []
        for t in range(0, len(self.cards), 4):
            trick = [(seat_after(leader, k), c) for k, c in enumerate(self.cards[t:t + 4])]
            winner = None
            if len(trick) == 4:
                led = trick[0][1][1]
                winner = max(trick, key=lambda p: (p[1][1] == trump, p[1][1] == led, -RANKS.index(p[1][0])))[0]
                leader = winner
            out.append((trick, winner))
        return out

    def tricks_won(self, side):
        return sum(1 for _, winner in self.tricks() if winner and side_of(winner) == side)

    @property
    def over(self):
        return self.passed_out or len(self.cards) == 52

    @property
    def turn(self):
        """The seat whose call or card is next (dummy, when it's dummy's card), or None."""
        if self.over:
            return None
        if not self.auction_over:
            return self.caller(len(self.calls))
        tricks = self.tricks()
        if not tricks:
            return seat_after(self.declarer)
        trick, winner = tricks[-1]
        return winner or seat_after(trick[-1][0])

    def remaining(self, seat):
        return [c for c in self.hands[seat] if c not in self.cards]

    def suit_led(self):
        """The suit to follow, or None when the next card leads to a trick."""
        return self.cards[len(self.cards) // 4 * 4][1] if len(self.cards) % 4 else None

    def legal_cards(self, seat):
        cards, led = self.remaining(seat), self.suit_led()
        return [c for c in cards if c[1] == led] or cards

    # ---- the result ----

    def score_ns(self):
        """North-South's score once the board is over."""
        if self.passed_out:
            return 0
        level, strain, doubled, declarer = self.contract
        score = duplicate_score(level, strain, doubled, self.vulnerable(declarer), self.tricks_won(side_of(declarer)))
        return score if declarer in 'NS' else -score
