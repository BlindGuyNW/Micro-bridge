"""Micro Bridge at a command prompt: you are South, and the computer plays the other three seats.

    python app\\cli.py

Plain lines of text, one after the other, so that a screen reader can simply read the terminal.
"""
import queue
import re
import sys
import time

from bridge import RANKS, SEAT_NAMES, SUIT_NAMES, SUITS, call_text, hcp
from engine import SYSTEMS
from session import YOU, Session
from systemtext import card, chapter, chapters
from text import View, cap, load_settings, save_settings

HELP = """You are South. North is your partner; West and East are your opponents.

Bidding: type the call.
  1n, 2h, 3c ...   a bid
  p                pass
  x, xx            double, redouble
  2h?              what 2 hearts would mean, without bidding it

Playing: type the card, suit and rank in either order.
  sa or as         ace of spades
  h10 or ht        10 of hearts
  You play dummy's cards too when your side declares.

Looking:
  h  your hand              d  dummy
  t  current trick          l  last trick
  c  contract and tricks    a  auction
  e  explain latest calls   w  whose turn
  v  dealer, vulnerability  s  score
  b  whole board so far: hands you may see, auction and play

Bidding system:
  system   list the chapters about it       system 4   read chapter 4
  card     list the convention card's parts   card 2   read part 2
  card all   read the whole card

Game:
  i  hint                   u  undo your last call or card
  n  next deal              again   same deal again
  finish   the computer plays out the hand
  set      show or change settings
  ?        this help        q  quit"""

WORDS = {'hand': 'h', 'dummy': 'd', 'trick': 't', 'last': 'l', 'contract': 'c', 'auction': 'a', 'explain': 'e',
         'who': 'w', 'vul': 'v', 'score': 's', 'board': 'b', 'hint': 'i', 'undo': 'u', 'next': 'n', 'deal': 'n',
         'new': 'n', 'help': '?', 'quit': 'q', 'exit': 'q'}
CALLS = {'p': 'P', 'pass': 'P', 'x': 'X', 'dbl': 'X', 'double': 'X', 'xx': 'XX', 'rdbl': 'XX', 'redouble': 'XX'}


def suit_line(cards, suit):
    """A suit as newspapers print it: 'S: A Q 10 4', or a dash for a void."""
    return f'{suit}: ' + (' '.join('10' if c[0] == 'T' else c[0] for c in cards if c[1] == suit) or '-')


def parse_call(text):
    """'1n', '1nt', '1 heart', 'p' -> a call, or None."""
    if text in CALLS:
        return CALLS[text]
    m = re.fullmatch(r'([1-7]) ?(c|d|h|s|n|nt|clubs?|diamonds?|hearts?|spades?|no ?trumps?)', text)
    return m.group(1) + m.group(2)[0].upper() if m else None


def parse_card(text):
    """'sa', 'as', 's10', '10 s' -> a card, or None."""
    t = text.replace(' ', '').replace('10', 't').upper()
    if len(t) != 2:
        return None
    if t[0] in SUITS and t[1] in RANKS:
        t = t[1] + t[0]
    return t if t[0] in RANKS and t[1] in SUITS else None


class Cli:
    def __init__(self, settings=None, read=input, write=print, save=save_settings):
        self.read, self.write, self.save = read, write, save
        self.settings = settings or load_settings()
        self.events = queue.Queue()
        self.session = Session(lambda *event: self.events.put(event), self.settings['system'],
                               self.settings['level'], self.settings['play_for_partner'])
        self.view = View(self.session)

    @property
    def board(self):
        return self.session.board

    # ---- the loop: print what happens until it's your move, then prompt ----

    def run(self):
        self.write('Micro Bridge. Type ? for help.')
        try:
            self.start(self.session.new_board)
            while self.command(self.read(self.prompt()).strip().lower()):
                pass
        except (EOFError, KeyboardInterrupt):
            self.write('')
        finally:
            self.session.close()

    def wait(self, *until):
        """Print events up to and including one of these kinds, or an error. Nothing else prints meanwhile."""
        since, told = time.monotonic(), False
        while True:
            try:
                epoch, kind, data = self.events.get(timeout=.2)     # short, so that Ctrl+C gets through
            except queue.Empty:
                if not told and time.monotonic() - since > 3:
                    self.write('Thinking...')
                    told = True
                continue
            if epoch != self.session.epoch:
                continue
            since, told = time.monotonic(), False
            if kind == 'dummy':
                self.show_dummy_down()
            for line in self.view.event(kind, data):
                self.write(line)
            if kind == 'error' or kind in until:
                return

    def wait_for_turn(self):
        self.wait('your move', 'board over')

    def prompt(self):
        b = self.board
        if b.over:
            return 'Enter for the next deal: '
        if not self.session.waiting:
            return 'Undo or next: '                 # only after an error
        if not b.auction_over:
            return 'Your call: '
        led = f', {SUIT_NAMES[b.suit_led()]} led' if b.suit_led() else ''
        place = ('hand' if b.turn == YOU else 'dummy' if b.turn == b.dummy else SEAT_NAMES[b.turn])
        return f'Play from {place}{led}: '

    def command(self, text):
        """Do what was typed. False to quit."""
        b = self.board
        if not text:
            if b.over:
                self.start(self.session.new_board)
            return True
        if not b.over and self.move(text):
            return True
        word = WORDS.get(text, text)
        show = {'t': self.view.trick, 'l': self.view.last_trick, 'c': self.view.contract, 'a': self.view.auction,
                'e': self.view.meanings, 'w': self.view.turn, 'v': self.view.board_line, 's': self.view.score,
                'b': lambda: self.view.board_text(suit_line)}.get(word)
        do = {'h': self.show_hand, 'd': self.show_dummy, '?': lambda: self.write(HELP), 'i': self.hint, 'u': self.undo,
              'n': lambda: self.leave(self.session.new_board), 'again': lambda: self.leave(self.session.replay_board),
              'finish': self.finish}.get(word)
        if word == 'q':
            return False
        if show:
            self.write(show())
        elif do:
            do()
        elif word.split()[0] == 'set':
            self.set(word.split()[1:])
        elif word.split()[0] in ('system', 'card'):
            self.show_system(*word.split(maxsplit=1))
        elif b.over and (parse_call(text) or parse_card(text)):
            self.write('The board is over.')
        else:
            self.write(f'"{text}" is not a command, a call or a card. Type ? for help.')
        return True

    def move(self, text):
        """Make a call or play a card, or ask what a call means. False when the text is neither."""
        b = self.board
        if not b.auction_over:
            asking = len(text) > 1 and text.endswith('?')
            call = parse_call(text.rstrip('? ') if asking else text)
            if not call:
                return False
            if call not in b.legal_calls():
                self.write(f'{cap(call_text(call))} is not allowed now.')
            elif asking:
                if self.session.ask_meaning(call):
                    self.wait('meaning')
                    self.settle()
            elif self.session.make_call(call):
                self.wait_for_turn()
            return True
        card = parse_card(text)
        if not card:
            return False
        if card not in b.remaining(b.turn):
            where = 'your hand' if b.turn == YOU else 'dummy' if b.turn == b.dummy else f"{SEAT_NAMES[b.turn]}'s hand"
            self.write(f'That card is not in {where}. ' + self.prompt().rstrip(': ') + '.')
        else:
            refusal = self.view.refusal(b.turn, card)
            if refusal:
                self.write(refusal)
            elif self.session.play_card(card):
                self.wait_for_turn()
        return True

    def settle(self):
        """After a hint or a meaning, the session is ready for your move a moment after the answer."""
        end = time.monotonic() + 2
        while not self.session.waiting and time.monotonic() < end:
            time.sleep(.005)

    # ---- commands ----

    def write_hand(self, title, cards):
        self.write(title)
        for suit in SUITS:
            self.write(suit_line(cards, suit))

    def show_hand(self):
        cards = self.board.remaining(YOU)
        self.write_hand('Your hand' + (f', {hcp(cards)} points' if len(cards) == 13 else ''), cards)

    def show_dummy(self):
        seat, name = self.view.other_hand()
        if seat:
            self.write_hand(name, self.board.remaining(seat))
        else:
            self.write(self.view.dummy())

    def show_dummy_down(self):
        b = self.board
        if b.dummy != YOU:
            self.write_hand(f'Dummy, {SEAT_NAMES[b.dummy]}, {hcp(b.hands[b.dummy])} points', b.hands[b.dummy])
        elif self.session.your_seat() != YOU:       # you play for partner, whose hand you now see
            self.write_hand(f"{SEAT_NAMES[b.declarer]}'s hand, {hcp(b.hands[b.declarer])} points",
                            b.hands[b.declarer])

    def start(self, start):
        start()
        self.write('')
        self.write(self.view.board_line())
        self.show_hand()
        self.wait_for_turn()

    def leave(self, start):
        if not self.board.over and self.session.decisions:
            if not self.read('This board is not finished. Leave it? y or n: ').strip().lower().startswith('y'):
                return
        self.start(start)

    def undo(self):
        if self.session.undo():
            self.write('Undone.')
            self.wait_for_turn()
        else:
            self.write('Nothing to undo.')

    def hint(self):
        if self.session.ask_hint():
            self.wait('hint')
            self.settle()
        else:
            self.write('You can ask for a hint when it is your turn.')

    def finish(self):
        if self.session.finish():
            self.wait('board over')
        else:
            self.write('You can do this when it is your turn to play a card.')

    def show_system(self, what, choice=''):
        """'system' lists the chapters about the bidding system, 'card' the parts of its convention card."""
        system = self.settings['system']
        if what == 'system':
            titles = chapters(system)
            read = lambda n: chapter(system, n)
        else:
            parts = card(system)
            titles = [title for title, _ in parts]
            read = lambda n: parts[n - 1][1]
        numbers = range(1, len(titles) + 1)
        if what == 'card' and choice == 'all':
            chosen = numbers
        elif choice in map(str, numbers):
            chosen = [int(choice)]
        else:
            if choice:
                self.write(f'There is no {what} {choice}.')
            self.write(f'{dict(SYSTEMS)[system]}. To read one, type {what} and its number:')
            for n in numbers:
                self.write(f'  {n}: {titles[n - 1]}')
            return
        for n in chosen:
            self.write(f'{n}: {titles[n - 1]}')
            for line in read(n):
                self.write(line)
            if len(chosen) > 1:
                self.write('')

    def set(self, words):
        s = dict(self.settings)
        name, value = (words + ['', ''])[:2]
        systems = [code.lower() for code, _ in SYSTEMS]
        if name == 'level' and value in list('123456789'):
            s['level'] = int(value)
        elif name == 'system' and value in [str(n) for n in range(1, len(SYSTEMS) + 1)]:
            s['system'] = SYSTEMS[int(value) - 1][0]
        elif name == 'partner' and value in ('on', 'off'):
            s['play_for_partner'] = value == 'on'
        else:
            self.write(f'Level {s["level"]}. To change: set level 1 to 9. Higher is stronger and slower.')
            self.write(f'System {systems.index(s["system"].lower()) + 1}. To change: set system, and a number:')
            for n, (_, title) in enumerate(SYSTEMS, 1):
                self.write(f'  {n}: {title}')
            self.write(f'Partner {"on" if s["play_for_partner"] else "off"}. To change: set partner on, or off. '
                       'When on, you play the hand if partner is declarer.')
            return
        if s != self.settings:
            self.settings = s
            try:
                self.save(s)
            except OSError as e:
                self.write(f"The settings couldn't be saved. {e}")
            self.session.change_settings(s['system'], s['level'], s['play_for_partner'])
            if not self.board.over:
                self.wait_for_turn()
        self.write('Set.')


if __name__ == '__main__':
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(errors='replace')
    Cli().run()
