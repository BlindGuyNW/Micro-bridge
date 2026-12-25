"""What a bidding system's files say about it, as plain lines: the summary's chapters and the convention card.

Micro Bridge's own windows show these files in columns. Here each line stands on its own, for a screen reader.
"""
import re

from engine import table_files

SHORT = {'(f)': 'forcing', '(gf)': 'game forcing', '(n)': 'non-forcing', '(semi-forc.)': 'semi-forcing'}
TYPOS = {'Doubel': 'Double', 'stength': 'strength', 'inviation': 'invitation', 'intented': 'intended', 'goog': 'good',
         'neccessarily': 'necessarily', 'bids..': 'bids.', 'ReDbl.': 'redouble', 'Dbl.': 'double', '(*)': 'Note:', 'East Pass': 'East pass'}
SEATS = ['North', 'East', 'South', 'West']


def read_lines(system, name):
    with open(table_files(system)[f'{name}.{system}'], encoding='latin-1') as f:
        return [line.expandtabs(8).rstrip() for line in f.read().splitlines()]


# ---- the summary ----

def chapters(system):
    return [line.strip() for line in read_lines(system, 'SUMMINDX') if line.strip()]


def chapter(system, number):
    """A chapter's lines. An empty line comes before each heading."""
    return summary_lines([line[8:] for line in read_lines(system, f'SUMM{number:02}')])


def indent(line):
    return len(line) - len(line.lstrip())


def summary_lines(lines):
    out = []
    left, right = [], []        # one bid of a two-column part, and the answers beside it
    column = left_title = right_title = None
    after_answers = False       # the last lines were answers, so say when the bids themselves go on

    def flush():
        nonlocal after_answers
        bids, answers = tidy(left), tidy(right)
        if bids and after_answers:
            out.extend(['', left_title + ':'])
        out.extend(bids)
        if bids and answers:
            bid = bids[0].partition(':')[0]
            out.append(right_title + (':' if re.match('Over |.* Position', bid) else f' after {bid}:'))
        out.extend(answers)
        after_answers = bool(answers) or after_answers and not bids
        left.clear()
        right.clear()

    i = 0
    while i < len(lines):
        line = lines[i]
        i += 1
        if re.match(r' {0,2}[\[<]', line):                          # a heading
            flush()
            while line.count('[') > line.count(']'):
                line += ' ' + lines[i].strip()
                i += 1
            titles = re.findall(r'[\[<] *(.*?) *[\]>]', line)
            column, after_answers = None, False
            if len(titles) == 2:
                column, (left_title, right_title) = line.rindex('['), titles
            out += ['', titles[0].replace(' ?', '?') + ('' if titles[0].endswith('?') else ':')]
        elif column is None:
            left.append(line)
        elif not line:
            flush()
        else:
            a, b = line[:column].rstrip(), line[column:]
            unfinished = left and re.match(r' *\S+,(  |$)', left[-1])       # '2D,2H,' goes on with '2S'
            if a and indent(a) <= 2 and not unfinished:
                flush()
            if a:
                left.append(a)
            if b.strip():
                right.append(b)
    flush()
    return out[1:] if out and not out[0] else out


def fields(line):
    """The columns of a line: they're two or more spaces apart, or start with a mark such as (f)."""
    line = re.sub(r'(?<=\S) +(?=\((?:f|gf|n|semi-forc\.)\))', '  ', line.strip())
    return re.split(r' {2,}', line)


def tidy(lines):
    """Lines of one column, each made to stand on its own."""
    lines = [line for line in lines if line.strip()]
    out = []
    i = 0
    while i < len(lines):
        line = lines[i]
        i += 1
        if 'NORTH' in line:                                         # an auction, four calls to a line
            before = line.split('NORTH')[0].strip()
            calls = []
            while i < len(lines) and re.match(r' {8,}(\d[CDHSN]|Dbl|ReDbl|Pass)', lines[i]):
                calls += lines[i].split()
                i += 1
            out.append(polish(f'{before} ' + ', '.join(f'{SEATS[n % 4]} {c}' for n, c in enumerate(calls))))
            continue
        after = lines[i] if i < len(lines) else ''
        parts = fields(line)
        if parts[0].endswith(',') and after and len(fields(after)[0]) <= 5:     # '2D,2H,' and below it '2S'
            more = fields(after)
            out.append(join([parts[0] + more[0]] + parts[1:]))
            if more[1:]:
                out.append(join(more[1:]))
            i += 1
        elif len(parts) == 1 and re.fullmatch(r'(Doubel jump|Reverse or double|Jump to|Jump|Double)', parts[0]):
            out.append(join([f'{parts[0]} {fields(after)[0]}'] + fields(after)[1:]))    # a name on two lines
            i += 1
        elif len(parts) == 2 and '-4NT' in parts[0] and '-4NT' in parts[1]:             # two auctions
            out += [polish(p) for p in parts]
        else:
            out.append(join(parts))
    return out


def join(parts):
    """'Jump raise', '10-11', 'Limit raise.' -> 'Jump raise: 10-11 Limit raise.'"""
    arrow = parts[0].startswith('-> ')
    first = parts[0][3:].strip() if arrow else parts[0]
    names = len(parts) > 1 and re.search('[A-Za-z]', first) and not re.search(r'[:.\])]$|: |^\((f|gf)\)|^(Over|after)$|^after ', first)
    if re.match(r'\d\.', first) and len(parts) > 1:
        names = True
    text = first + (': ' if names else ' ') + '  '.join(parts[1:])
    return polish(('then ' if arrow else '') + text)


def polish(text):
    for old, new in TYPOS.items():
        text = text.replace(old, new)
    text = re.sub(r'(\d)- (\d)', r'\1-\2', text)                    # '6- 9'
    text = re.sub(r'(?<=[:)] )( *)- ?(\d+)', r'up to \2', text)     # ' -15'
    text = re.sub(r'\b(\d+)-(?=\s|$)', r'\1+', text)                # '10-'
    text = re.sub(r'\[([^\]]+)\]', r'\1:', text)
    for mark, words in SHORT.items():
        text = re.sub(re.escape(mark) + r'\s*(?=\S)', words + ', ', text).replace(mark, words)
    return re.sub(r'\s+', ' ', text).replace(' :', ':').replace('::', ':').strip()


# ---- the convention card ----

# One line for each line of a CONVEN file, whose lines are always the same; its own labels are cut short.
#   # a new section        - a heading, nothing to say        ? yes or no        + more about the line before
#   A | B   one of several boxes about A: only those that are ticked are named        anything else: a text
CARD = """
System
General approach
-
Forcing openings | 2C
Forcing openings | all two bids
Forcing openings | Acol twos
Other forcing openings
-
Opening one in a suit, balanced, at least
Opening one in a suit, unbalanced, at least
# Notrump openings
1NT
+
-
Stayman | forcing
Stayman | non-forcing
Stayman | four responses
-
? 2D transfer over 1NT
? 2H transfer over 1NT
? Texas transfers over 1NT
2S over 1NT
2NT over 1NT
3C over 1NT
3D over 1NT
3H or 3S over 1NT
? Lebensohl
+
+
+
2NT
+
? Puppet Stayman over 2NT
-
? Jacoby transfers over 2NT
? Texas transfers over 2NT
? Minor suit Stayman over 2NT
Special responses
+
3NT
# Major suit openings
1H promises | 5 or more
1H promises | 4 or more
1H promises | 4 or more in third or fourth seat
1S promises | 5 or more
1S promises | 4 or more
1S promises | 4 or more in third or fourth seat
-
Double raise | forcing
Double raise | invitational
Double raise | weak
Double raise after an overcall
-
Conventional raises | 2NT
Conventional raises | 3NT
Conventional raises | splinter
Other raises
1NT response forcing | yes
1NT response forcing | semi-forcing
2NT response
3NT response
Other
+
# Minor suit openings
1C promises | 4 or more
1C promises | 3 or more
1C promises | other
1D promises | 4 or more
1D promises | 3 or more
1D promises | other
-
Double raise | forcing
Double raise | invitational
Double raise | weak
Double raise after an overcall
? Single raise forcing
Other raises
1NT response to 1C
2NT response
3NT response
Other
+
# 2C opening
High card points
-
? Strong
+
+
2NT response
+
# 2D opening
High card points
-
? Weak
? Flannery
+
-
2NT response
+
# 2H opening
High card points
-
? Weak
+
+
2NT response
+
# 2S opening
High card points
-
? Weak
+
+
2NT response
+
# Other conventions
? New minor forcing
? Checkback Stayman
Fourth suit forcing | for one round
Fourth suit forcing | to game
+
+
+
+
+
+
# Notrump overcalls
1NT overcall
Responses
Jump to 2NT
Jump to 2NT shows | both minors
Jump to 2NT shows | the two lowest unbid suits
Other
# Defense against notrump
Used against | weak notrump
Used against | strong notrump
Used in | the direct seat
Used in | the balancing seat
2C shows
2D shows
2H shows
2S shows
Other
+
# Over the opponents' takeout double
-
New suit forcing | at the one level
New suit forcing | at the two level
-
Jump shift | forcing
Jump shift | invitational
Jump shift | weak
-
? Redouble denies a fit
2NT
Other
+
# Against the opponents' preempts
Double of a weak two | takeout
Double of a weak two | optional
Double of a weak two | penalty
Double of a three bid | takeout
Double of a three bid | optional
Double of a three bid | penalty
Conventional takeout
+
# Special doubles
Takeout doubles, points
Negative doubles
Responsive doubles
Other
+
# Simple overcalls
High card points at the one level
? Often light
-
New suit response | forcing
New suit response | non-forcing but constructive
New suit response | non-forcing
Cue bid
Jump raise
Other
# Jump overcalls
Strength | strong
Strength | intermediate
Strength | weak
Special responses
+
# Opening preempts
Not vulnerable | light
Not vulnerable | sound
Not vulnerable | solid
Vulnerable | light
Vulnerable | sound
Vulnerable | solid
Other
+
# Direct cue bid
-
Strong takeout | over a minor
Strong takeout | over a major
-
Natural | over clubs
Natural | over diamonds
Natural | over artificial bids
? Two suits
+
+
# Slam conventions
? Gerber
+
4NT
+
""".strip().splitlines()


def card(system):
    """The convention card: [(title, lines)]."""
    lines = read_lines(system, 'CONVEN')[4:]
    while lines and not lines[-1]:
        lines.pop()
    if len(lines) != len(CARD):
        raise ValueError(f'The card of {system} has {len(lines)} lines, not {len(CARD)}')
    sections = [('General', [])]
    boxes = {}                                      # of the section: what each group's line will say
    for label, line in zip(CARD, lines):
        value = re.sub(r'\s+', ' ', line.partition(':')[2]).strip()
        for old, new in TYPOS.items():
            value = value.replace(old, new)
        out = sections[-1][1]
        if label.startswith('# '):
            sections.append((label[2:], []))
            boxes = {}
        elif label == '-':
            continue
        elif label.startswith('? '):
            out.append(f'{label[2:]}: {"yes" if value == "1" else "no"}')
        elif ' | ' in label:
            group, option = label.split(' | ')
            if group not in boxes:
                boxes[group] = (len(out), [])
                out.append('')
            place, ticked = boxes[group]
            if value == '1':
                ticked.append(option)
            out[place] = f'{group}: {", ".join(ticked) or "no"}'
        elif value:
            out.append(value if label == '+' else f'{label}: {value}')
    return sections
