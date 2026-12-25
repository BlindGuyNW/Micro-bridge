"""A game in progress: you, the robots, undo and scores. The robots think on a thread of their own.

The screen calls the methods below and gets events back through `listener(epoch, kind, data)`, on the
robots' thread. Whatever cancels thinking (undo, a new deal) raises `epoch`; events from an older epoch are stale.
"""
import queue
import threading

from bridge import Board, seat_after
from engine import EngineError, Robot, Runtime

YOU = 'S'


class Cancelled(Exception):
    pass


class Session:
    def __init__(self, listener, system='SAY', level=4, play_for_partner=True):
        self.listener = listener
        self.system, self.level = system, level
        self.play_for_partner = play_for_partner    # you play the hand when partner is declarer
        self.epoch = 0
        self.lock = threading.RLock()               # guards the board, epoch and robots
        self.board = None
        self.meanings = {}                          # index of a call -> Meaning
        self.decisions = []                         # (calls, cards) on the table before each move of yours
        self.results = []                           # finished boards: (board, North-South's score)
        self.finishing = False                      # the computer is playing your cards too
        self.waiting = False                        # it's your move
        self.runtime = None
        self.robots = {}
        self.alive = set()
        self.jobs = queue.Queue()
        self.thread = threading.Thread(target=self._work, daemon=True)
        self.thread.start()

    # ---- whose move it is ----

    def your_seat(self):
        """The seat you act for: declarer's, when you play the hand for partner."""
        partner = seat_after(YOU, 2)
        return partner if self.play_for_partner and self.board.declarer == partner else YOU

    def actor(self):
        """The seat that decides the next call or card: declarer's, for dummy's cards."""
        turn = self.board.turn
        return self.board.declarer if self.board.auction_over and turn == self.board.dummy else turn

    def is_your_move(self):
        return not self.finishing and self.actor() == self.your_seat()

    def visible(self, seat):
        """Whether you may see that seat's cards."""
        return (self.board.over or seat in (YOU, self.your_seat())
                or (seat == self.board.dummy and self.board.dummy_shown))

    # ---- what the screen asks for ----

    def new_board(self, board=None):
        with self.lock:
            number = self.board.number + 1 if self.board else 1
            self._cancel()
            self.board = board or Board(number)
            self.meanings, self.decisions, self.finishing = {}, [], False
            self._submit(self._advance)

    def replay_board(self):
        """The same cards again, from the first call. An earlier result on them no longer counts."""
        old = self.board
        self.results = [r for r in self.results if r[0] is not old]
        self.new_board(Board(old.number, old.hands))

    def make_call(self, call):
        with self.lock:
            if not self.waiting or self.board.auction_over or call not in self.board.legal_calls():
                return False
            self._your_move()
            self._add_call(call)
            self._submit(self._advance)
            return True

    def play_card(self, card):
        with self.lock:
            if not self.waiting or not self.board.auction_over or card not in self.board.legal_cards(self.board.turn):
                return False
            self._your_move()
            self._add_card(card)
            self._submit(self._advance)
            return True

    def undo(self):
        """Back to your last call or card."""
        with self.lock:
            if not self.decisions:
                return False
            self._cancel()
            calls, cards = self.decisions.pop()
            del self.board.calls[calls:]
            del self.board.cards[cards:]
            self.meanings = {i: m for i, m in self.meanings.items() if i < calls}
            self.results = [r for r in self.results if r[0] is not self.board]
            self.finishing = False
            self._submit(self._advance)
            return True

    def finish(self):
        """Let the computer play the rest, your cards included."""
        with self.lock:
            if not self.waiting or not self.board.auction_over:
                return False
            self._your_move()
            self.finishing = True
            self._submit(self._advance)
            return True

    def ask_hint(self):
        return self._aside(self._hint)

    def ask_meaning(self, call):
        if self.board.auction_over or call not in self.board.legal_calls():
            return False
        return self._aside(lambda epoch: self._meaning(epoch, call))

    def change_settings(self, system, level, play_for_partner):
        """Takes effect at once; the board goes on from where it is."""
        with self.lock:
            self._cancel()
            self.system, self.level, self.play_for_partner = system, level, play_for_partner
            if self.board and not self.board.over:
                self._submit(self._advance)

    def close(self):
        with self.lock:
            self._cancel()
        self.jobs.put(None)
        self.thread.join(5)

    # ---- the board changes here; the lock is held ----

    def _your_move(self):
        self.waiting = False
        self.decisions.append((len(self.board.calls), len(self.board.cards)))

    def _add_call(self, call, meaning=None):
        seat = self.board.turn
        if meaning:
            self.meanings[len(self.board.calls)] = meaning
        self.board.calls.append(call)
        self._emit('call', seat=seat, call=call, meaning=meaning)
        if self.board.auction_over:
            self._emit('auction over')
            self._check_over()

    def _add_card(self, card):
        seat = self.board.turn
        self.board.cards.append(card)
        self._emit('card', seat=seat, card=card)
        if len(self.board.cards) == 1:
            self._emit('dummy')
        if len(self.board.cards) % 4 == 0:
            self._emit('trick', winner=self.board.tricks()[-1][1])
        self._check_over()

    def _check_over(self):
        if self.board.over:
            self.results.append((self.board, self.board.score_ns()))
            self._emit('board over')

    def _cancel(self):
        self.epoch += 1
        self.waiting = False
        for robot in self.alive:
            robot.kill()

    def _emit(self, kind, **data):
        self.listener(self.epoch, kind, data)

    def _submit(self, job):
        self.jobs.put((self.epoch, job))

    # ---- the robots' thread ----

    def _work(self):
        epoch = None
        while True:
            item = self.jobs.get()
            if item is None or item[0] != epoch:        # the robots of a cancelled board are of no use
                self._drop_robots()
            if item is None:
                break
            epoch, job = item
            try:
                self._check(epoch)
                self._prepare()
                try:
                    job(epoch)
                except EngineError:
                    self._check(epoch)
                    self._drop_robots()                 # one fresh start; a robot can be rebuilt at any point
                    job(epoch)
            except Cancelled:
                pass
            except Exception as e:
                with self.lock:
                    if epoch == self.epoch:
                        self._emit('error', message=str(e))
        if self.runtime:
            self.runtime.close()

    def _check(self, epoch):
        if epoch != self.epoch:
            raise Cancelled

    def _prepare(self):
        wanted = (self.system, self.level)
        if not self.runtime or self.runtime.wanted != wanted:
            self._drop_robots()
            if self.runtime:
                self.runtime.close()
            self.runtime = Runtime(*wanted)
            self.runtime.wanted = wanted

    def _start_robot(self, epoch, seat):
        with self.lock:
            self._check(epoch)
            robot = Robot(self.runtime, self.board, seat)
            self.alive.add(robot)
        robot.set_up()
        return robot

    def _end_robot(self, robot):
        with self.lock:
            self.alive.discard(robot)
        robot.close()

    def _drop_robots(self):
        for robot in list(self.alive):
            self._end_robot(robot)
        self.robots = {}

    def _advance(self, epoch):
        """Robots call and play until it's your move or the board is over."""
        while True:
            with self.lock:
                self._check(epoch)
                if self.board.over:
                    return
                if self.is_your_move():
                    self.waiting = True
                    self._emit('your move')
                    return
                seat, bidding = self.actor(), not self.board.auction_over
            if not bidding:                     # dummy's robot is done, and so is one whose hand you play
                for other in list(self.robots):
                    if other == self.board.dummy or (other == self.your_seat() and not self.finishing):
                        self._end_robot(self.robots.pop(other))
            if seat not in self.robots:
                self.robots[seat] = self._start_robot(epoch, seat)
            robot = self.robots[seat]
            answer = robot.bid() if bidding else robot.play()
            with self.lock:
                self._check(epoch)
                if bidding:
                    self._add_call(*answer)
                else:
                    self._add_card(answer)

    def _aside(self, job):
        """A question for a robot in your seat, asked while it's your move."""
        with self.lock:
            if not self.waiting:
                return False
            self.waiting = False
            self._submit(lambda epoch: self._answer_aside(epoch, job))
            return True

    def _answer_aside(self, epoch, job):
        """Like a move, a question gets one fresh start. It stays the screen's turn to wait until it's settled."""
        message = None
        try:
            job(epoch)
        except EngineError:
            self._check(epoch)
            try:
                job(epoch)
            except EngineError as e:
                message = str(e)
        with self.lock:
            self._check(epoch)
            self.waiting = True
            if message:
                self._emit('error', message=message)

    def _hint(self, epoch):
        robot = self._start_robot(epoch, self.your_seat())
        try:
            if self.board.auction_over:
                data = {'card': robot.play()}
            else:
                call, meaning = robot.bid()
                data = {'call': call, 'meaning': meaning}
        finally:
            self._end_robot(robot)
        with self.lock:
            self._check(epoch)
            self._emit('hint', **data)

    def _meaning(self, epoch, call):
        robot = self._start_robot(epoch, self.your_seat())
        try:
            meaning = robot.meaning(call)
        finally:
            self._end_robot(robot)
        with self.lock:
            self._check(epoch)
            self._emit('meaning', call=call, meaning=meaning)
