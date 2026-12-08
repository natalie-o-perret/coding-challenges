import re
from itertools import permutations
from pathlib import Path


def maximum(weights):
    def score(order):
        return sum(
            weights[a][b] + weights[b][a] for a, b in zip(order, order[1:] + order[:1])
        )

    return max(score((0,) + rest) for rest in permutations(range(1, len(weights))))


def solve(source, include_self=False):
    edges = {}
    guests = set()
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(
            r"([A-Za-z]+) would (gain|lose) (\d+) happiness units by sitting next to ([A-Za-z]+)\.",
            line.strip(),
        )
        if match is None:
            raise ValueError(f"Invalid happiness statement: {line}")
        a, sign, amount, b = match.groups()
        if a == b or (a, b) in edges:
            raise ValueError("Self or duplicate happiness statement")
        edges[a, b] = int(amount) * (1 if sign == "gain" else -1)
        guests.update((a, b))
    names = sorted(guests)
    if len(names) < 2:
        raise ValueError("Expected at least two guests")
    weights = [[0 if a == b else edges[a, b] for b in names] for a in names]
    if include_self:
        for row in weights:
            row.append(0)
        weights.append([0] * (len(names) + 1))
    return maximum(weights)


SAMPLE = """Alice would gain 54 happiness units by sitting next to Bob.
Alice would lose 79 happiness units by sitting next to Carol.
Alice would lose 2 happiness units by sitting next to David.
Bob would gain 83 happiness units by sitting next to Alice.
Bob would lose 7 happiness units by sitting next to Carol.
Bob would lose 63 happiness units by sitting next to David.
Carol would lose 62 happiness units by sitting next to Alice.
Carol would gain 60 happiness units by sitting next to Bob.
Carol would gain 55 happiness units by sitting next to David.
David would gain 46 happiness units by sitting next to Alice.
David would lose 7 happiness units by sitting next to Bob.
David would gain 41 happiness units by sitting next to Carol.
"""
assert solve(SAMPLE) == 330
assert solve(SAMPLE, True) == 286
assert maximum([[0, -1, -1], [-1, 0, -1], [-1, -1, 0]]) == -6

print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
