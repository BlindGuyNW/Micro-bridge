"""What the game says, in words: shared by the window (main.py) and the command line (cli.py)."""
import json
import os

from bridge import SEAT_NAMES, SUIT_NAMES, SUITS, call_text, card_text, hand_text, hcp, side_of, suit_text
from engine import SYSTEMS
from session import YOU

SETTINGS_FILE = os.path.join(os.environ.get('APPDATA') or os.path.expanduser('~'), 'MicroBridge', 'settings.json')
DEFAULTS = {'system': 'SAY', 'level': 4, 'play_for_partner': True, 'speak': True}
VUL_TEXT = {'NONE': 'Nobody is vulnerable', 'NS': 'You are vulnerable', 'EW': 'The opponents are vulnerable',
            'ALL': 'Everyone is vulnerable'}

def who(seat):
    return 'You' if seat == YOU else SEAT_NAMES[seat]


def verb(seat, you, other):
    return f'You {you}' if seat == YOU else f'{SEAT_NAMES[seat]} {other}'


def contract_text(board):
    level, strain, doubled, declarer = board.contract
    return (call_text(f'{level}{strain}') + {'': '', 'X': ' doubled', 'XX': ' redoubled'}[doubled]
            + f' by {"you" if declarer == YOU else SEAT_NAMES[declarer]}')


def result_text(board):
    if board.passed_out:
        return 'Passed out. No score.'
    level, _, _, declarer = board.contract
    over = board.tricks_won(side_of(declarer)) - level - 6
    made = 'made exactly' if over == 0 else f'made with {over} over' if over > 0 else f'down {-over}'
    score = board.score_ns()
    return f'{contract_text(board)}, {made}. {abs(score)} points to {"your side" if score > 0 else "the opponents"}.'


def cap(text):
    return text[:1].upper() + text[1:]


def load_settings():
    try:
        with open(SETTINGS_FILE, encoding='utf-8') as f:
            saved = json.load(f)
        s = {k: saved.get(k, v) for k, v in DEFAULTS.items()}
        if s['system'] == 'GBO':        # once offered as a third system, but its tables are the same as BLL's
            s['system'] = 'BLL'
        if s['system'] in dict(SYSTEMS) and s['level'] in range(1, 10):
            return s
    except (OSError, ValueError, AttributeError):
        pass
    return dict(DEFAULTS)


def save_settings(settings):
    os.makedirs(os.path.dirname(SETTINGS_FILE), exist_ok=True)
    with open(SETTINGS_FILE, 'w', encoding='utf-8') as f:
        json.dump(settings, f, indent=2)


class View:
    """Describes a session from where you sit. It never tells of cards you may not see."""

    def __init__(self, session):
        self.session = session

    @property
    def board(self):
        return self.session.board

    def deal(self):
        return f'{self.board_line()} {hand_text(self.board.hands[YOU])} {hcp(self.board.hands[YOU])} points.'

    def event(self, kind, data):
        """An event from the session, as sentences. None for 'your move' and 'dummy': the screens show those."""
        b = self.board
        if kind == 'call':
            text = f'{who(data["seat"])}: {call_text(data["call"])}.'
            if data['meaning'] and data['meaning'].alert:
                text += f' {data["meaning"].alert.rstrip(".")}.'
            return [text]
        if kind == 'auction over' and b.contract:
            out = [f'The contract is {contract_text(b)}.']
            if self.session.your_seat() != YOU:
                out.append(f'You play the hand for {SEAT_NAMES[b.declarer]}.')
            return out
        if kind == 'card':
            return [f'{cap(self.player(data["seat"]))}: {card_text(data["card"])}.']
        if kind == 'trick':
            seat = data['winner']
            return ['Dummy wins the trick.' if self.player(seat) == 'dummy'
                    else verb(seat, 'win the trick.', 'wins the trick.')]
        if kind == 'board over':
            return [cap(result_text(b))]
        if kind == 'hint':
            if 'card' in data:
                return [f'The computer would play the {card_text(data["card"])}.']
            meaning = data['meaning'].text
            return [f'The computer would call {call_text(data["call"])}.' + (f' {meaning}.' if meaning else '')]
        if kind == 'meaning':
            return [f'{cap(call_text(data["call"]))} shows: {data["meaning"].text or "nothing particular"}.']
        if kind == 'error':
            return [f'Something went wrong. {data["message"]}. Undo, or start a new deal, to go on.']
        return []

    def refusal(self, seat, card):
        """Why you can't play that seat's card now, or None when you can."""
        b = self.board
        if b.over:
            return 'The board is over.'
        if not b.auction_over:
            return 'The auction is still going on.'
        if not self.session.waiting:
            return "It isn't your turn."
        if seat != b.turn:
            return ('Play from your own hand.' if b.turn == YOU else "It's dummy's turn to play." if b.turn == b.dummy
                    else f"Play from {SEAT_NAMES[b.turn]}'s hand.")
        if card not in b.legal_cards(seat):
            return f'You must follow suit: {SUIT_NAMES[b.suit_led()]}.' if b.suit_led() else 'That card is not there.'
        return None

    def auction_row(self, i):
        meaning = self.session.meanings.get(i)
        text = f'{who(self.board.caller(i))}: {call_text(self.board.calls[i])}'
        return f'{text}. {meaning.text}' if meaning and meaning.text else text

    def hand(self):
        cards = self.board.remaining(YOU)
        if not cards:
            return ('Your hand is empty.')
        points = f' {hcp(cards)} points.' if len(cards) == 13 else ''
        return (f'Your hand. {hand_text(cards)}{points}')

    def other_hand(self):
        """The other seat whose cards you see, and what to call it."""
        b, seat = self.board, self.session.your_seat()
        if seat != YOU:
            return seat, f"{SEAT_NAMES[seat]}'s hand"
        return (b.dummy, 'Dummy') if b.dummy_shown and b.dummy != YOU else (None, '')

    def dummy(self):
        seat, name = self.other_hand()
        if not seat:
            return ('You are dummy.' if self.board.dummy == YOU else "Dummy isn't on the table yet.")
        cards = self.board.remaining(seat)
        return (f'{name}. {hand_text(cards)}' if cards else f'{name} is empty.')

    def suit(self, suit, dummy):
        seat, name = self.other_hand() if dummy else (YOU, 'You')
        if not seat:
            return self.dummy()
        return (f'{name}, {suit_text(self.board.remaining(seat), suit)}')

    def player(self, seat):
        """'you', 'dummy' or the seat. Your own hand is always you, also when it's dummy."""
        return 'you' if seat == YOU else 'dummy' if seat == self.board.dummy else SEAT_NAMES[seat]

    def trick_text(self, trick):
        return ', '.join(f'{self.player(s)} {card_text(c)}' for s, c in trick)

    def trick(self):
        tricks = self.board.tricks()
        if not tricks or tricks[-1][1]:
            return ('Nothing has been played to this trick.')
        return (cap(self.trick_text(tricks[-1][0])) + '.')

    def last_trick(self):
        done = [t for t in self.board.tricks() if t[1]]
        if not done:
            return ('No trick has been finished yet.')
        trick, winner = done[-1]
        return (f'{cap(self.trick_text(trick))}. Won by {self.player(winner)}.')

    def contract_line(self):
        b = self.board
        return (f'{contract_text(b)}. Your side has {b.tricks_won("NS")}, the opponents {b.tricks_won("EW")}. '
                f'Declarer needs {b.contract[0] + 6}.')

    def contract(self):
        b = self.board
        if b.passed_out:
            return ('The board was passed out.')
        if b.contract:
            return (cap(self.contract_line()))
        last = b.last_bid()
        doubled = {'': '', 'X': ', doubled', 'XX': ', redoubled'}[b.doubled()]
        return ('Nobody has bid yet.' if last is None else
                 f'The last bid is {call_text(b.calls[last])} by {who(b.caller(last))}{doubled}.')

    def auction(self):
        b = self.board
        return (', '.join(f'{who(b.caller(i))} {call_text(c)}' for i, c in enumerate(b.calls)) + '.' if b.calls
                 else 'Nobody has called yet.')

    def meanings(self, selected=None):
        """What one call meant (its place in the auction), or else the calls since your own last one."""
        b = self.board
        which = list(range(len(b.calls)))[-3:] if selected is None else [selected]
        rows = []
        for i in which:
            if b.caller(i) == YOU and len(which) > 1:
                continue
            row = self.auction_row(i)
            if row == f'{who(b.caller(i))}: {call_text(b.calls[i])}':
                row += '. Shows nothing particular' if i in self.session.meanings else '. Your own call'
            rows.append(row + '.')
        return (' '.join(rows) or 'Nobody has called yet.')

    def turn(self):
        b = self.board
        if b.over:
            return ('The board is over.')
        seat = b.turn
        name = self.player(seat)
        return (f'{cap(name)} to {"play" if b.auction_over else "call"}.'
                 + ('' if self.session.waiting else ' The computer is thinking.'))

    def board_line(self):
        b = self.board
        return (f'Board {b.number}. {verb(b.dealer, "deal", "deals")}. {VUL_TEXT[b.vul]}.')

    def score(self):
        results = self.session.results
        if not results:
            return ('No board has been finished yet.')
        total = sum(score for _, score in results)
        where = 'level' if total == 0 else f'{abs(total)} points {"ahead" if total > 0 else "behind"}'
        return (f'{len(results)} board{"s" if len(results) > 1 else ""} played. Your side is {where}. '
                 f'Last board: {result_text(results[-1][0])}')

    def board_text(self, suit_line=lambda cards, suit: cap(suit_text(cards, suit))):
        """The board so far. Only the hands you may see: all four once it's over."""
        b = self.board
        out = [f'Board {b.number}. {verb(b.dealer, "deal", "deals")}. {VUL_TEXT[b.vul]}.', '']
        if b.over:
            out += [cap(result_text(b)), '']
        for seat in 'SNWE':
            if self.session.visible(seat):
                out += [f'{SEAT_NAMES[seat]}, {hcp(b.hands[seat])} points, as dealt']
                out += [f'  {suit_line(b.hands[seat], s)}' for s in SUITS] + ['']
        out += ['Auction'] + [f'  {self.auction_row(i)}' for i in range(len(b.calls))]
        if b.contract:
            out += ['', f'Contract: {contract_text(b)}', '', 'Play']
            for n, (trick, winner) in enumerate(b.tricks(), 1):
                won = f'. Won by {self.player(winner)}' if winner else ''
                out.append(f'  Trick {n}: {self.trick_text(trick)}{won}')
        return '\n'.join(out)
