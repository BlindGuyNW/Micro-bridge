"""Micro Bridge for screen readers: you are South, and the computer plays the other three seats."""
import sys
import time

import wx

from bridge import SEAT_NAMES, SUITS, call_text, card_text, hand_text
from engine import SYSTEMS
from session import YOU, Session
from text import VUL_TEXT, View, cap, load_settings, save_settings

HELP = """You are South. North is your partner, and West and East are your opponents. The computer plays all three.

BIDDING
When it's your turn, focus moves to the Calls list. Arrow to a call and press Enter to make it.
Or type it: 1 to 7, then C, D, H, S or N for notrump. P is pass, X is double and R is redouble.
Typing only selects the call. Enter makes it.
M: what the selected call would mean, before you make it.

PLAYING
When it's your turn, focus moves to the hand to play from. Arrow to a card and press Enter to play it.
Left and right arrow: previous or next suit.
If your partner is declarer, you play the hand for them. You can turn that off in Settings.

READING (from any list, while you bid or play)
H: your hand
D: dummy
1, 2, 3, 4 during the play: your clubs, diamonds, hearts or spades. With Shift: dummy's.
T: the current trick
L: the last trick
C: the contract and the tricks won
A: the auction
E: what the latest calls mean. In the Auction list, what the selected call means.
W: whose turn it is
V: the board, the dealer and who is vulnerable
S: the score
I: a hint from the computer

GAME
Ctrl+N: next deal
Ctrl+Z: undo, back to your last call or card
Ctrl+F: let the computer play the rest of the hand
Ctrl+R: play the same deal again
Ctrl+B: the whole board as text, to read at your own pace
Ctrl+comma: settings

Tab moves between the calls, your hand, dummy, the auction and the log. The log keeps everything announced."""


class Speech:
    """Speaks through the running screen reader (NVDA, JAWS ...), or a Windows voice when there is none."""

    def __init__(self):
        try:
            from accessible_output2.outputs.auto import Auto
            self.output = Auto()
        except Exception as e:
            print('No speech output:', e, file=sys.stderr)
            self.output = None

    def say(self, text, interrupt=False):
        try:
            if self.output:
                self.output.speak(text, interrupt=interrupt)
                self.output.braille(text)
        except Exception as e:
            print('Speech failed:', e, file=sys.stderr)


class TextDialog(wx.Dialog):
    """Text to read with the arrow keys. Escape closes it."""

    def __init__(self, parent, title, text):
        super().__init__(parent, title=title, size=(700, 550), style=wx.DEFAULT_DIALOG_STYLE | wx.RESIZE_BORDER)
        box = wx.BoxSizer(wx.VERTICAL)
        view = wx.TextCtrl(self, value=text, style=wx.TE_MULTILINE | wx.TE_READONLY)
        view.SetName(title)
        box.Add(view, 1, wx.EXPAND | wx.ALL, 8)
        box.Add(wx.Button(self, wx.ID_CLOSE, '&Close'), 0, wx.ALIGN_RIGHT | wx.ALL, 8)
        self.SetSizer(box)
        self.SetEscapeId(wx.ID_CLOSE)
        view.SetInsertionPoint(0)
        view.SetFocus()


class SettingsDialog(wx.Dialog):
    def __init__(self, parent, settings):
        super().__init__(parent, title='Settings')
        box = wx.BoxSizer(wx.VERTICAL)

        def choice(label, items, selected):
            box.Add(wx.StaticText(self, label=label), 0, wx.LEFT | wx.TOP, 8)
            c = wx.Choice(self, choices=items)
            c.SetSelection(selected)
            box.Add(c, 0, wx.EXPAND | wx.LEFT | wx.RIGHT, 8)
            return c
        levels = {1: '1, fastest', 4: '4, recommended', 9: '9, strongest and slowest'}
        self.level = choice('&Playing strength:', [levels.get(n, str(n)) for n in range(1, 10)], settings['level'] - 1)
        self.system = choice('&Bidding system, for all four players:', [name for _, name in SYSTEMS],
                             [code for code, _ in SYSTEMS].index(settings['system']))
        self.partner = wx.CheckBox(self, label='Play the &hand for partner when partner is declarer')
        self.partner.SetValue(settings['play_for_partner'])
        self.speak = wx.CheckBox(self, label='&Announce calls and cards through the screen reader')
        self.speak.SetValue(settings['speak'])
        box.Add(self.partner, 0, wx.ALL, 8)
        box.Add(self.speak, 0, wx.ALL, 8)
        box.Add(self.CreateButtonSizer(wx.OK | wx.CANCEL), 0, wx.ALIGN_RIGHT | wx.ALL, 8)
        self.SetSizerAndFit(box)
        self.level.SetFocus()

    def settings(self):
        return {'system': SYSTEMS[self.system.GetSelection()][0], 'level': self.level.GetSelection() + 1,
                'play_for_partner': self.partner.GetValue(), 'speak': self.speak.GetValue()}


class MainFrame(wx.Frame):
    def __init__(self, speech, settings=None):
        super().__init__(None, title='Micro Bridge', size=(1000, 700))
        self.speech = speech
        self.settings = settings or load_settings()
        self.session = Session(lambda *event: wx.CallAfter(self.on_event, *event), self.settings['system'],
                               self.settings['level'], self.settings['play_for_partner'])
        self.view = View(self.session)
        self.items = {}                 # list box -> the calls or cards behind its rows
        self.pending = []               # announcements waiting to be spoken
        self.typed = ('', 0.0)          # level digit typed for a bid, and when
        self.last_event = time.monotonic()
        self.said_thinking = False
        self.closing = False
        self.build_window()
        self.build_menu()
        self.Bind(wx.EVT_CHAR_HOOK, self.on_key)
        self.Bind(wx.EVT_CLOSE, self.on_close)
        self.speak_timer = wx.Timer(self)
        self.Bind(wx.EVT_TIMER, lambda e: self.speak_pending(), self.speak_timer)
        self.think_timer = wx.Timer(self)
        self.Bind(wx.EVT_TIMER, lambda e: self.check_thinking(), self.think_timer)
        self.think_timer.Start(500)

    @property
    def board(self):
        return self.session.board

    # ---- the window ----

    def build_window(self):
        panel = wx.Panel(self)
        panel.SetFont(panel.GetFont().Scaled(1.4))
        outer = wx.BoxSizer(wx.VERTICAL)
        self.status = wx.StaticText(panel, label='')
        outer.Add(self.status, 0, wx.EXPAND | wx.ALL, 8)
        row = wx.BoxSizer(wx.HORIZONTAL)

        def list_box(label):
            column = wx.BoxSizer(wx.VERTICAL)
            text = wx.StaticText(panel, label=label)            # a screen reader names the list after it
            column.Add(text, 0, wx.BOTTOM, 4)
            box = wx.ListBox(panel, style=wx.LB_SINGLE)
            box.SetName(label.replace('&', '').rstrip(':'))
            column.Add(box, 1, wx.EXPAND)
            self.items[box] = []
            return column, box, text
        columns = {}
        for name, label in (('calls', 'Calls:'), ('hand', 'Your hand:'), ('dummy', 'Dummy:'), ('auction', 'Auction:')):
            columns[name], box, text = list_box(label)
            setattr(self, name + '_list', box)
            setattr(self, name + '_label', text)
            row.Add(columns[name], 1, wx.EXPAND | wx.ALL, 8)
        outer.Add(row, 2, wx.EXPAND)
        column, self.log_list, _ = list_box('Log:')
        outer.Add(column, 1, wx.EXPAND | wx.ALL, 8)
        panel.SetSizer(outer)

    def build_menu(self):
        bar = wx.MenuBar()

        def menu(title, entries):
            m = wx.Menu()
            for entry in entries:
                if entry is None:
                    m.AppendSeparator()
                    continue
                label, action = entry
                item = m.Append(wx.ID_ANY, label)
                self.Bind(wx.EVT_MENU, lambda e, a=action: a(), item)
            bar.Append(m, title)
        # Single-letter keys are shown in the label only: as real accelerators they'd break typing elsewhere.
        menu('&Game', [('&Next deal\tCtrl+N', self.next_deal), ('Play this deal &again\tCtrl+R', self.same_deal),
                       ('&Undo\tCtrl+Z', self.undo), ('&Finish the hand for me\tCtrl+F', self.finish), None,
                       ('&Settings...\tCtrl+,', self.show_settings), ('E&xit\tAlt+F4', self.Close)])
        menu('&Read', [('Your &hand (H)', self.reader('hand')), ('&Dummy (D)', self.reader('dummy')),
                       ('Current &trick (T)', self.reader('trick')), ('&Last trick (L)', self.reader('last_trick')),
                       ('&Contract and tricks (C)', self.reader('contract')), ('&Auction (A)', self.reader('auction')),
                       ('&Explain the latest calls (E)', self.read_meanings), ('&Whose turn (W)', self.reader('turn')),
                       ('Dealer and &vulnerability (V)', self.reader('board_line')), ('&Score (S)', self.reader('score')), None,
                       ('Whole &board as text\tCtrl+B', self.show_board)])
        menu('&Advice', [('&Hint (I)', self.hint), ('&Meaning of the selected call (M)', self.ask_meaning)])
        menu('&Help', [('&Keys and how to play\tF1', self.show_help)])
        self.SetMenuBar(bar)

    def fill(self, box, items, rows):
        """Change a list only when it has changed, and keep the selection near where it was."""
        if self.items[box] == items and box.GetStrings() == rows:
            return
        old = box.GetSelection()
        was = self.items[box][old] if 0 <= old < len(self.items[box]) else None
        self.items[box] = items
        box.Set(rows)
        if rows:
            box.SetSelection(items.index(was) if was in items else min(max(old, 0), len(rows) - 1))

    def refresh(self):
        b = self.board
        your_seat = self.session.your_seat()
        calls = b.legal_calls() if self.session.waiting and not b.auction_over else []
        self.fill(self.calls_list, calls, [cap(call_text(c)) for c in calls])
        hand = b.remaining(YOU)
        self.fill(self.hand_list, hand, [cap(card_text(c)) for c in hand])
        # The other hand you see: dummy, or partner's hand when you are dummy and play it.
        other = your_seat if your_seat != YOU else b.dummy if b.dummy_shown else None
        shown = b.remaining(other) if other and other != YOU else []
        label = (f"{SEAT_NAMES[other]}, declarer's hand:" if other and other != b.dummy
                 else f'Dummy, {SEAT_NAMES[b.dummy]}:' if other and other != YOU else 'Dummy:')
        if self.dummy_label.GetLabel() != label:
            self.dummy_label.SetLabel(label)
            self.dummy_list.SetName(label.rstrip(':'))
        self.fill(self.dummy_list, shown, [cap(card_text(c)) for c in shown])
        self.fill(self.auction_list, list(range(len(b.calls))), [self.view.auction_row(i) for i in range(len(b.calls))])
        text = f'Board {b.number}. {VUL_TEXT[b.vul]}.'
        if b.contract:
            text += f' {cap(self.view.contract_line())}'
        self.status.SetLabel(text)

    # ---- speaking ----

    def say(self, text, interrupt=False):
        """An answer to a key you pressed."""
        self.speech.say(text, interrupt)

    def announce(self, text):
        """Something that happened: into the log, and spoken. Spoken a moment later, after any change of focus,
        because a screen reader may drop what it is saying when the focus moves."""
        self.log_list.Append(text)
        self.items[self.log_list].append(text)
        self.log_list.EnsureVisible(self.log_list.GetCount() - 1)
        if self.settings['speak']:
            self.pending.append(text)
            self.speak_timer.StartOnce(120)

    def speak_pending(self):
        if self.pending:
            self.speech.say(' '.join(self.pending))
            self.pending = []

    def check_thinking(self):
        b = self.board
        busy = b and not b.over and not self.session.waiting
        if busy and not self.said_thinking and time.monotonic() - self.last_event > 3 and self.settings['speak']:
            self.said_thinking = True
            self.speech.say('Thinking')

    # ---- events from the game ----

    def on_event(self, epoch, kind, data):
        if self.closing or epoch != self.session.epoch:
            return
        self.last_event, self.said_thinking = time.monotonic(), False
        b = self.board
        if kind == 'dummy':
            if b.dummy == YOU:
                self.announce('Your hand goes down as dummy.')
            else:
                self.announce(f'Dummy, {SEAT_NAMES[b.dummy]}: {hand_text(b.hands[b.dummy])}')
        for text in self.view.event(kind, data):
            if kind in ('hint', 'meaning'):
                self.say(text)
            else:
                self.announce(text + (' Press Control N for the next deal.' if kind == 'board over' else ''))
        self.refresh()
        if kind == 'your move':
            self.your_move()

    def your_move(self):
        b = self.board
        if not b.auction_over:
            if self.calls_list.GetCount():
                self.calls_list.SetSelection(0)
            self.focus(self.calls_list)
            self.announce('Your call.')
            return
        seat = b.turn
        box = self.hand_list if seat == YOU else self.dummy_list
        legal = b.legal_cards(seat)
        selected = self.selected(box)
        if legal and selected not in legal:
            box.SetSelection(self.items[box].index(legal[0]))
        self.focus(box)
        place = 'your hand' if seat == YOU else 'dummy' if seat == b.dummy else f"{SEAT_NAMES[seat]}'s hand"
        two_hands = b.declarer == self.session.your_seat()
        self.announce(f'Play from {place}.' if two_hands else 'Your turn.')

    def focus(self, box):
        """Move the focus, unless you're reading the auction or the log or are in another window."""
        if self.FindFocus() not in (self.auction_list, self.log_list) and self.FindFocus() is not box:
            box.SetFocus()

    # ---- keys ----

    def selected(self, box):
        i = box.GetSelection()
        return self.items[box][i] if 0 <= i < len(self.items[box]) else None

    def on_key(self, event):
        key, box = event.GetKeyCode(), self.FindFocus()
        if not self.board or event.ControlDown() or event.AltDown() or not self.handle_key(key, event.ShiftDown(), box):
            event.Skip()

    def handle_key(self, key, shift, box):
        """True when the key was used."""
        b = self.board
        if key in (wx.WXK_RETURN, wx.WXK_NUMPAD_ENTER):
            return self.press_enter(box)
        if key in (wx.WXK_LEFT, wx.WXK_RIGHT) and box in (self.hand_list, self.dummy_list):
            self.jump_suit(box, 1 if key == wx.WXK_RIGHT else -1)
            return True
        if wx.WXK_NUMPAD0 <= key <= wx.WXK_NUMPAD9:
            key = ord('0') + key - wx.WXK_NUMPAD0
        letter = chr(key).upper() if 32 < key < 127 else ''
        if not letter:
            return False
        if not b.auction_over and self.type_call(letter):
            return True
        if letter in '1234' and b.auction_over:
            self.say(self.view.suit('CDHS'[int(letter) - 1], dummy=shift))
            return True
        action = {'H': self.reader('hand'), 'D': self.reader('dummy'), 'T': self.reader('trick'), 'L': self.reader('last_trick'),
                  'C': self.reader('contract'), 'A': self.reader('auction'), 'E': self.read_meanings, 'W': self.reader('turn'),
                  'V': self.reader('board_line'), 'S': self.reader('score'), 'I': self.hint, 'M': self.ask_meaning}.get(letter)
        if action:
            action()
        return letter.isalnum()         # other letters and digits mustn't move the list selection

    def type_call(self, letter):
        """Select a call as it's typed: a level then a strain, or P, X, R."""
        digit, when = self.typed
        self.typed = ('', 0.0)
        if letter in '1234567':
            self.typed = (letter, time.monotonic())
            return True
        call = {'P': 'P', 'X': 'X', 'R': 'XX'}.get(letter)
        if digit and letter in 'CDHSN' and time.monotonic() - when < 3:
            call = digit + letter
        if not call:
            return False
        if not self.session.waiting:
            self.say("It isn't your turn.")
        elif call in self.items[self.calls_list]:
            self.calls_list.SetSelection(self.items[self.calls_list].index(call))
            if self.FindFocus() is self.calls_list:
                self.say(cap(call_text(call)), interrupt=True)
            else:
                self.calls_list.SetFocus()
        else:
            self.say(f'{cap(call_text(call))} is not allowed now.')
        return True

    def jump_suit(self, box, step):
        cards, card = self.items[box], self.selected(box)
        if not card:
            return
        suits = [s for s in SUITS if any(c[1] == s for c in cards)]
        i = suits.index(card[1]) + step
        if not 0 <= i < len(suits):
            self.say('No more suits.')
            return
        target = next(n for n, c in enumerate(cards) if c[1] == suits[i])
        box.SetSelection(target)
        self.say(cap(card_text(cards[target])), interrupt=True)

    def press_enter(self, box):
        b = self.board
        if box is self.calls_list:
            call = self.selected(box)
            if not call or not self.session.make_call(call):
                self.say("It isn't your turn to call.")
            return True
        if box not in (self.hand_list, self.dummy_list):
            return False
        seat = YOU if box is self.hand_list else b.dummy if self.session.your_seat() == YOU else b.declarer
        card = self.selected(box)
        refusal = self.view.refusal(seat, card)
        if refusal:
            self.say(refusal + (' Press Control N for the next deal.' if b.over else ''))
        else:
            self.session.play_card(card)
        return True

    # ---- reading ----

    def reader(self, what):
        return lambda: self.say(getattr(self.view, what)())

    def read_meanings(self):
        """The selected call in the auction list, else the latest calls."""
        chosen = self.selected(self.auction_list) if self.FindFocus() is self.auction_list else None
        self.say(self.view.meanings(chosen))

    def show_board(self):
        self.show_text('Board', self.view.board_text())

    # ---- commands ----

    def start_deal(self, start):
        self.pending = []
        start()
        self.last_event = time.monotonic()
        self.announce(self.view.deal())
        self.refresh()

    def sure(self):
        if not self.board or self.board.over or not self.session.decisions:
            return True
        return wx.MessageBox('This board is not finished. Leave it?', 'Micro Bridge', wx.YES_NO | wx.ICON_QUESTION,
                             self) == wx.YES

    def next_deal(self):
        if self.sure():
            self.start_deal(self.session.new_board)

    def same_deal(self):
        if self.sure():
            self.start_deal(self.session.replay_board)

    def undo(self):
        if self.session.undo():
            self.pending = []
            self.last_event = time.monotonic()
            self.announce('Undone.')
            self.refresh()
        else:
            self.say('Nothing to undo.')

    def finish(self):
        if not self.session.finish():
            self.say('You can do this when it is your turn to play a card.')
        else:
            self.announce('The computer plays the rest.')

    def hint(self):
        self.say('Asking.' if self.session.ask_hint() else 'You can ask for a hint when it is your turn.')

    def ask_meaning(self):
        call = self.selected(self.calls_list)
        if not call or not self.session.ask_meaning(call):
            self.say('Select a call in the Calls list first, when it is your turn to call.')

    def show_text(self, title, text):
        with TextDialog(self, title, text) as d:
            d.ShowModal()

    def show_help(self):
        self.show_text('Keys and how to play', HELP)

    def show_settings(self):
        with SettingsDialog(self, self.settings) as d:
            if d.ShowModal() != wx.ID_OK:
                return
            new = d.settings()
        if new == self.settings:
            return
        engine_changed = any(new[k] != self.settings[k] for k in ('system', 'level', 'play_for_partner'))
        self.settings = new
        try:
            save_settings(new)
        except OSError as e:
            self.say(f"The settings couldn't be saved. {e}")
        if engine_changed:
            self.pending = []
            self.session.change_settings(new['system'], new['level'], new['play_for_partner'])
            self.refresh()

    def on_close(self, event):
        if event.CanVeto() and not self.sure():
            event.Veto()
            return
        self.closing = True
        self.speak_timer.Stop()
        self.think_timer.Stop()
        self.session.close()
        self.Destroy()


def main():
    app = wx.App()
    frame = MainFrame(Speech())
    frame.Show()
    wx.CallAfter(frame.next_deal)
    app.MainLoop()


if __name__ == '__main__':
    main()
