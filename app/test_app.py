"""Tests for the accessible game.   app\\.venv\\Scripts\\python -m unittest discover -s app

The window is made but never shown, so nothing takes the focus or speaks.
"""
import os
import random
import tempfile
import threading
import time
import unittest
from unittest import mock

import wx

import bridge
import cli
import main
from bridge import Board, duplicate_score
from engine import SYSTEMS, Meaning
from session import YOU, Session
from systemtext import card, chapter, chapters
from text import DEFAULTS, load_settings


def board(number=1, seed=7):
    return Board(number, rng=random.Random(seed))


class Rules(unittest.TestCase):
    def test_scores(self):
        for args, score in [((3, 'N', '', False, 9), 400), ((4, 'S', '', True, 10), 620), ((2, 'H', '', False, 9), 140),
                            ((5, 'C', '', True, 11), 600), ((6, 'S', '', True, 12), 1430), ((7, 'N', '', False, 13), 1520),
                            ((1, 'N', '', False, 7), 90), ((2, 'S', 'X', False, 8), 470), ((2, 'S', 'X', True, 9), 870),
                            ((1, 'C', 'XX', False, 7), 230), ((4, 'S', 'XX', True, 11), 1480),
                            ((3, 'N', '', True, 7), -200), ((4, 'H', 'X', False, 6), -800), ((4, 'H', 'X', True, 7), -800),
                            ((4, 'H', 'X', False, 9), -100), ((4, 'H', 'XX', True, 8), -1000), ((1, 'D', 'X', False, 7), 140)]:
            self.assertEqual(duplicate_score(*args), score, args)

    def test_auction(self):
        b = board()                                             # North deals
        self.assertNotIn('X', b.legal_calls())
        b.calls = ['1H']
        self.assertIn('X', b.legal_calls())
        self.assertNotIn('1D', b.legal_calls())
        self.assertIn('1S', b.legal_calls())
        b.calls = ['1H', 'P']
        self.assertNotIn('X', b.legal_calls())                  # partner's bid
        b.calls = ['1H', 'X']
        self.assertIn('XX', b.legal_calls())
        self.assertNotIn('X', b.legal_calls())
        b.calls = ['P', 'P', 'P']
        self.assertFalse(b.auction_over)
        b.calls.append('P')
        self.assertTrue(b.passed_out and b.over)
        b.calls = ['1H', 'P', '2H', 'X', 'P', 'P', 'P']
        self.assertEqual(b.contract, (2, 'H', 'X', 'N'))        # North named hearts first
        self.assertEqual((b.dummy, b.turn), ('S', 'E'))

    def test_play(self):
        full = lambda s: [r + s for r in bridge.RANKS]
        b = Board(1, {'N': full('S'), 'E': full('H'), 'S': full('D'), 'W': full('C')})
        b.calls = ['1S', 'P', 'P', 'P']
        b.cards = ['AH', 'AD', 'AC']
        self.assertEqual(b.turn, 'N')
        b.cards.append('2S')
        self.assertEqual((b.tricks()[0][1], b.turn), ('N', 'N'))    # the small trump wins
        b = board()
        b.calls = ['1N', 'P', 'P', 'P']
        led = b.hands['E'][0]
        b.cards = [led]
        follow = [c for c in b.hands['S'] if c[1] == led[1]]
        self.assertEqual(b.legal_cards('S'), follow or b.hands['S'])

    def test_meanings(self):
        info = 'HCP=0-40,Total=0-40,C=0-13,D=0-13,H=0-13,S=5-13.'
        self.assertEqual(Meaning(['1N', 'P'], '2H', 'Jacoby transfer.', info).text, 'Jacoby transfer. 5 or more spades')
        none = info.replace('5-13', '0-13')
        self.assertEqual(Meaning(['1N', 'P'], '2C', '', none).text, 'Stayman')
        self.assertEqual(Meaning([], 'P', '', none).text, '')


class Systems(unittest.TestCase):
    def test_every_chapter_and_card(self):
        for system, _ in SYSTEMS:
            self.assertEqual(len(chapters(system)), 11)
            for n in range(1, 12):
                lines = chapter(system, n)
                self.assertGreater(len(lines), 5)
                for line in lines:                              # no columns, marks or lone brackets left
                    self.assertNotRegex(line, r'  |\t|\[|\]|\(g?f\)|::|NORTH')
            self.assertEqual(len(card(system)), 19)

    def test_columns_become_lines(self):
        lines = chapter('SAY', 4)
        at = lines.index("Opener's rebids after 2D:")
        self.assertEqual(lines[at + 1:at + 5],
                         ['2H: Automatically.', '3H: Good support and maximum.', '', 'Responses:'])
        self.assertIn('2D,2H,2S: 6-10 Weak Two.', chapter('SAY', 5))
        self.assertIn('North 1S, East 2H, South 2S, West 3H, North double', chapter('SAY', 8))

    def test_card(self):
        sayc, two_over_one = dict(card('SAY')), dict(card('BLL'))
        self.assertIn('Texas transfers over 1NT: no', sayc['Notrump openings'])
        self.assertIn('Texas transfers over 1NT: yes', two_over_one['Notrump openings'])
        self.assertIn('Stayman: non-forcing', sayc['Notrump openings'])
        self.assertIn('1NT response forcing: semi-forcing', two_over_one['Major suit openings'])
        self.assertIn('4NT: Roman Key Card Blackwood (0314)', two_over_one['Slam conventions'])

    def test_commands(self):
        out = []
        game = cli.Cli(dict(DEFAULTS), None, out.append, None)
        self.addCleanup(game.session.close)
        for args, expected in [(('system',), '  7: Slam conventions'), (('system', '7'), '4H: 1 Ace'),
                               (('card',), '  19: Slam conventions'), (('card', '19'), 'Gerber: yes'),
                               (('card', 'all'), '1: General'), (('system', '12'), 'There is no system 12.')]:
            out.clear()
            game.show_system(*args)
            self.assertIn(expected, out)

    def test_old_setting(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, 'settings.json')
            with open(path, 'w') as f:
                f.write('{"system": "GBO", "level": 6}')
            with mock.patch('text.SETTINGS_FILE', path):
                s = load_settings()
        self.assertEqual((s['system'], s['level']), ('BLL', 6))


class Player:
    """Plays South through the session, like someone who always takes the first legal move."""

    def __init__(self, **settings):
        self.events, self.your_move, self.done, self.errors = [], threading.Event(), threading.Event(), []
        self.answers = {}
        self.answered = threading.Event()
        self.session = Session(self.listen, level=1, **settings)

    def listen(self, epoch, kind, data):
        self.events.append((kind, data))
        if kind == 'your move':
            self.your_move.set()
        if kind == 'board over':
            self.done.set()
        if kind == 'error':
            self.errors.append(data['message'])
            self.your_move.set()
            self.done.set()
        if kind in ('hint', 'meaning'):
            self.answers[kind] = data
            self.answered.set()

    def wait(self, event, what):
        if not event.wait(50) or self.errors:
            raise AssertionError(f'waiting for {what}: {self.errors or "timed out"}')
        event.clear()

    def wait_turn(self):
        end = time.time() + 50
        while not self.session.waiting:
            if time.time() > end or self.errors:
                raise AssertionError(f'waiting for my turn: {self.errors or "timed out"}')
            time.sleep(.01)


class Games(unittest.TestCase):
    def game(self, **settings):
        p = Player(**settings)
        self.addCleanup(p.session.close)
        return p

    def play_out(self, p):
        s = p.session
        deadline = time.time() + 55
        while not p.done.is_set():
            self.assertLess(time.time(), deadline, 'the board took too long')
            if not p.your_move.wait(0.1):
                continue
            p.your_move.clear()
            if p.errors or s.board.over:
                break
            if s.board.auction_over:
                self.assertTrue(s.play_card(s.board.legal_cards(s.board.turn)[0]))
            else:
                self.assertTrue(s.make_call('P'))
        self.assertEqual(p.errors, [])
        self.assertTrue(s.board.over)

    def boards(self, play_for_partner):
        p = self.game(play_for_partner=play_for_partner)
        for number in (1, 2):
            p.done.clear()
            p.session.new_board(board(number, seed=number + 10))
            self.play_out(p)
        self.assertEqual(len(p.session.results), 2)

    def test_boards_playing_for_partner(self):
        self.boards(True)

    def test_boards_as_dummy(self):
        self.boards(False)

    def test_declaring_undo_hint_finish(self):
        # South has a hand to open and the others are weak, so South declares.
        hands = {'S': 'AKQJ2.AK3.AK2.32', 'N': '9876.542.543.654', 'E': 'T5.QJT9.QJT9.QJT', 'W': '43.876.876.AK987'}
        hands = {seat: [r + s for s, rs in zip('SHDC', text.split('.')) for r in rs] for seat, text in hands.items()}
        p = self.game()
        s = p.session
        s.new_board(Board(3, hands))                            # South deals
        p.wait(p.your_move, 'the first call')
        self.assertFalse(s.make_call('XX'))
        self.assertTrue(s.ask_meaning('1S'))
        p.wait(p.answered, 'a meaning')
        self.assertIn('spades', p.answers['meaning']['meaning'].text)
        p.wait_turn()
        self.assertTrue(s.ask_hint())
        p.wait(p.answered, 'a hint')
        self.assertIn(p.answers['hint']['call'], s.board.legal_calls())
        p.wait_turn()
        s.make_call('4S')
        while not s.board.auction_over:
            if not s.make_call('P'):
                time.sleep(.01)
        self.assertEqual(s.board.declarer, 'S')
        p.wait_turn()
        self.assertEqual((s.board.turn, len(s.board.cards)), ('N', 1))
        before = list(s.board.cards)
        s.play_card(s.board.legal_cards('N')[0])
        self.assertTrue(s.undo())                               # while East is thinking
        self.assertEqual(s.board.cards, before)
        p.wait_turn()
        s.play_card(s.board.legal_cards('N')[-1])
        p.wait_turn()
        self.assertTrue(s.ask_hint())
        p.wait(p.answered, 'a card hint')
        self.assertIn(p.answers['hint']['card'], s.board.legal_cards(s.board.turn))
        p.wait_turn()
        self.assertTrue(s.finish())
        p.wait(p.done, 'the end')
        self.assertEqual((len(s.board.cards), len(s.results)), (52, 1))
        self.assertEqual(sorted(s.board.cards), sorted(c for h in hands.values() for c in h))
        self.assertTrue(s.undo())                               # after the end: the result goes too
        self.assertEqual(s.results, [])


class CommandLine(unittest.TestCase):
    def test_typing(self):
        for text, call in [('1n', '1N'), ('1nt', '1N'), ('2 hearts', '2H'), ('p', 'P'), ('xx', 'XX'), ('8c', None),
                           ('h', None)]:
            self.assertEqual(cli.parse_call(text), call, text)
        for text, card in [('sa', 'AS'), ('as', 'AS'), ('s10', 'TS'), ('10s', 'TS'), ('h t', 'TH'), ('5d', '5D'),
                           ('d', None), ('ak', None), ('1s', None)]:
            self.assertEqual(cli.parse_card(text), card, text)
        self.assertEqual(cli.suit_line(['AS', 'TS', '4S', '2H'], 'S'), 'S: A 10 4')
        self.assertEqual(cli.suit_line(['AS'], 'C'), 'C: -')

    def test_a_board(self):
        out, saved = [], []
        state = {'looked': False, 'undone': False, 'after': iter(['', 'q'])}
        script = iter(['?', 'system', 'system 4', 'card 2', 'h', 'd', 'c', 'e', 'set', 'set level 2', 'set level 1', '1n?', 'i', 'zz', 'xx', 'q9'])

        def read(prompt):
            out.append(prompt)
            b = game.board
            if b.number > 3:
                return 'q'
            if b.over:
                return next(state['after'])
            self.assertTrue(game.session.waiting, out[-12:])
            if not b.auction_over:
                return next(script, 'p')
            if not state['looked']:
                state['looked'] = iter(['h', 'd', 't', 'l', 'c', 'a', 'e', 'w', 'v', 's', 'b', 'i'])
            command = next(state['looked'], None)
            if command:
                return command
            if len(b.cards) > 8 and not state['undone']:
                state['undone'] = True
                return 'u'
            card = b.legal_cards(b.turn)[0]
            return (card[1] + card[0]).lower()
        game = cli.Cli(dict(DEFAULTS, level=1), read, out.append, saved.append)
        first = game.session.new_board
        game.session.new_board = lambda: first(board(3, seed=7)) if game.board is None else first()
        game.run()
        text = '\n'.join(out)
        print('\n--- the terminal ---\n' + text)
        self.assertNotIn('went wrong', text)
        for part in ('4: 1NT opening and responses', 'Stayman: non-forcing', 'S: K Q 9 7', '1 notrump shows', 'The computer would call', '"zz" is not', 'Redouble is not allowed',
                     'Undone.', 'The computer would play', 'Trick 1:', 'Board 4.'):
            self.assertIn(part, text)
        self.assertEqual([s['level'] for s in saved], [2, 1])
        self.assertFalse(game.session.thread.is_alive())


class FakeSpeech:
    def __init__(self):
        self.said = []

    def say(self, text, interrupt=False):
        self.said.append(text)


class Window(unittest.TestCase):
    def test_a_board_by_keyboard(self):
        app = wx.App()
        speech = FakeSpeech()
        frame = main.MainFrame(speech, dict(DEFAULTS, level=1))
        frame.sure = lambda: True
        problems = []
        app.OnExceptionInMainLoop = lambda: problems.append(__import__('traceback').format_exc()) or True

        def pump(until, seconds=50):
            loop = wx.GUIEventLoop()
            with wx.EventLoopActivator(loop):
                end = time.time() + seconds
                while not until():
                    self.assertFalse([x for x in speech.said if 'went wrong' in x])
                    self.assertLess(time.time(), end, speech.said[-5:])
                    while loop.Pending():
                        loop.Dispatch()
                    app.ProcessPendingEvents()
                    time.sleep(.005)

        def said(key, box=None, shift=False):
            n = len(speech.said)
            self.assertTrue(frame.handle_key(ord(key), shift, box))
            return ' '.join(speech.said[n:])
        s = frame.session
        try:
            frame.start_deal(lambda: s.new_board(board(3, seed=7)))     # South deals
            ready = lambda: s.waiting and (frame.calls_list.GetCount() > 0 or s.board.auction_over)
            pump(ready)
            self.assertEqual(frame.calls_list.GetString(0), 'Pass')
            self.assertEqual(frame.hand_list.GetCount(), 13)
            self.assertIn('points', said('H'))
            self.assertIn('Nobody has bid', said('C'))
            self.assertIn("isn't on the table", said('D'))
            said('1'), said('N')
            self.assertEqual(frame.selected(frame.calls_list), '1N')
            self.assertIn('not allowed', said('X'))
            said('P')
            self.assertEqual(frame.selected(frame.calls_list), 'P')
            self.assertNotIn('West,', frame.view.board_text())               # hidden hands stay hidden
            moves = 0
            while not s.board.over:
                if s.board.auction_over:
                    box = frame.hand_list if s.board.turn == YOU else frame.dummy_list
                    self.assertIn(frame.selected(box), s.board.legal_cards(s.board.turn))
                    if moves == 0:
                        self.assertIn('Declarer needs', said('C'))
                        for key in 'HDTLCAEWVS1234':
                            self.assertTrue(said(key, box), key)
                            self.assertTrue(said(key, box, shift=True), key)
                        frame.handle_key(wx.WXK_RIGHT, False, box)
                    if frame.selected(box) not in s.board.legal_cards(s.board.turn):
                        n = len(speech.said)
                        frame.press_enter(box)
                        self.assertIn('follow suit', speech.said[n])
                        box.SetSelection(frame.items[box].index(s.board.legal_cards(s.board.turn)[0]))
                    moves += 1
                else:
                    box = frame.calls_list
                before = len(s.board.calls) + len(s.board.cards)
                self.assertTrue(frame.press_enter(box))
                pump(lambda: s.board.over or (s.waiting and len(s.board.calls) + len(s.board.cards) > before))
                pump(lambda: s.board.over or not wx.GetApp().HasPendingEvents())
            pump(lambda: any('next deal' in x for x in speech.said), 5)
            self.assertIn('East,', frame.view.board_text())
            self.assertIn('1 board played', said('S'))
            self.assertEqual(problems, [])
            print('\n--- what was announced ---\n' + '\n'.join(frame.log_list.GetStrings()[:24]) + '\n...\n'
                  + frame.log_list.GetStrings()[-1])
        finally:
            frame.closing = True
            frame.speak_timer.Stop()
            frame.think_timer.Stop()
            s.close()
            frame.Destroy()


if __name__ == '__main__':
    unittest.main()
