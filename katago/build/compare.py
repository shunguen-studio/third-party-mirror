"""Compares our build of KataGo with its author's: both answer the same positions.

Usage: python compare.py <author's katago.exe> <our katago.exe> <analysis .cfg> <network> [<human network>]

The positions come from games on 9x9, 13x13 and 19x19 that the author's program plays by the
network's own policy, always the same ones. Each is evaluated once without a search: two builds
round differently in the last digits, and more than LIMITS is an error. Some are then searched with
all the processor's threads. A search differs from itself when it is run again, so only the mean of
the differences has a limit, SEARCH_LIMITS. The exit code is 1 when the programs do not agree.
"""

import json
import os
import random
import subprocess
import sys
import threading
from statistics import mean

LIMITS = {
    'winrate': 1e-4, 'scoreLead': 1e-2, 'ownership': 1e-3, 'policy': 1e-4,
    'humanWinrate': 1e-4, 'humanScoreMean': 1e-2, 'humanPolicy': 1e-4,
}
SEARCH_LIMITS = {'winrate': 0.05, 'scoreLead': 1}
SEARCHED, VISITS = 45, 100  # one position in so many is searched, with so many visits
SIZES = {9: (4, 60), 13: (3, 130), 19: (3, 240)}  # board: games, moves in a game
COLUMNS = 'ABCDEFGHJKLMNOPQRST'


class Engine:
    def __init__(self, program, config, network, human, at_once):
        threads = os.cpu_count() // at_once
        settings = f'numAnalysisThreads={at_once},numSearchThreadsPerAnalysisThread={threads}'
        settings += ',nnRandomize=false,logDir=,logToStderr=false'
        command = [os.path.abspath(program), 'analysis', '-config', config, '-model', network]
        command += ['-human-model', human] if human else []
        self.program = program
        self.human = human
        self.process = subprocess.Popen(
            command + ['-override-config', settings],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True,
        )

    def ask(self, positions, visits=1):
        """The answers to (board size, moves) pairs, in their order."""
        queries = []
        for number, (size, moves) in enumerate(positions):
            query = {
                'id': str(number), 'moves': moves, 'boardXSize': size, 'boardYSize': size,
                'rules': 'japanese' if size == 19 else 'chinese', 'komi': 6.5 if size == 19 else 7.5,
                'maxVisits': visits, 'includePolicy': True, 'includeOwnership': True,
            }
            if self.human:
                query['overrideSettings'] = {'humanSLProfile': 'rank_5k'}
            queries.append(json.dumps(query) + '\n')
        # Beside the reading: with many queries, each side would wait for the other to read.
        threading.Thread(target=self.send, args=[queries]).start()
        answers = {}
        for _ in positions:
            line = self.process.stdout.readline()
            if not line:
                sys.exit(f'{self.program} ended before its last answer.')
            answer = json.loads(line)
            if 'rootInfo' not in answer:
                sys.exit(f'no analysis: {answer}')
            answers[int(answer['id'])] = answer
        return [answers[number] for number in range(len(positions))]

    def send(self, queries):
        self.process.stdin.writelines(queries)
        self.process.stdin.flush()

    def close(self):
        self.process.stdin.close()
        if self.process.wait():
            sys.exit(f'{self.program} ended with exit code {self.process.returncode}.')


def play(engine):
    """Games by the policy with a little chance, so that they differ: all positions and answers."""
    chance = random.Random(1)
    games = [(size, []) for size, (count, _) in SIZES.items() for _ in range(count)]
    positions, answers = [], []
    for turn in range(max(length for _, length in SIZES.values())):
        going = [(size, moves) for size, moves in games if turn < SIZES[size][1] and len(moves) == turn]
        for (size, moves), answer in zip(going, engine.ask(going)):
            positions.append((size, list(moves)))
            answers.append(answer)
            policy = [max(value, 0) for value in answer['policy'][: size * size]]
            if max(policy) > 0:  # else only a pass is left, and the game stops here
                point = chance.choices(range(size * size), [value**1.5 for value in policy])[0]
                place = COLUMNS[point % size] + str(size - point // size)
                moves.append(['BW'[turn % 2], place])
    return positions, answers


def searched(program, *files, positions):
    engine = Engine(program, *files, at_once=1)
    answers = engine.ask(positions, VISITS)
    engine.close()
    return answers


def difference(key, one, other):
    if key in ('ownership', 'policy', 'humanPolicy'):
        return max(abs(a - b) for a, b in zip(one[key], other[key], strict=True))
    return abs(one['rootInfo'][key] - other['rootInfo'][key])


def compare(title, expected, found, limits, together):
    """Prints the differences, taken `together` by max or mean; whether all are within the limits."""
    print(f'{title}, {len(expected)} positions:')
    agree = True
    for key, limit in limits.items():
        pairs = zip(expected, found, strict=True)
        value = together(difference(key, one, other) for one, other in pairs)
        print(f'  {key:14} {value:.1e}  (limit {limit:.0e})')
        agree = agree and value <= limit
    return agree


def main():
    theirs, ours, config, network, *human = sys.argv[1:]
    files = (config, network, human[0] if human else None)
    limits = {key: limit for key, limit in LIMITS.items() if human or not key.startswith('human')}
    engine = Engine(theirs, *files, at_once=os.cpu_count())
    positions, expected = play(engine)
    engine.close()
    engine = Engine(ours, *files, at_once=os.cpu_count())
    found = engine.ask(positions)
    engine.close()
    raw = compare('Without a search, the largest differences', expected, found, limits, max)

    some = positions[::SEARCHED]
    expected, found = (searched(program, *files, positions=some) for program in (theirs, ours))
    search = compare('With a search, the mean differences', expected, found, SEARCH_LIMITS, mean)
    if not (raw and search):
        sys.exit('The two programs do not agree.')


main()
