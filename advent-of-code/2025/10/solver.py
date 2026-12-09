from functools import cache
import re

SAMPLE = "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}"


def parse(line):
    tokens = line.split()
    if len(tokens) < 3 or not re.fullmatch(r"\[[.#]+\]", tokens[0]):
        raise ValueError("invalid machine diagram")
    lights = tuple(int(c == "#") for c in tokens[0][1:-1])
    if not 1 <= len(lights) <= 60 or not 1 <= len(tokens) - 2 <= 20:
        raise ValueError("expected 1..60 lights and 1..20 buttons")
    buttons = []
    for token in tokens[1:-1]:
        if not re.fullmatch(r"\([0-9]+(?:,[0-9]+)*\)", token):
            raise ValueError("invalid button")
        indexes = list(map(int, token[1:-1].split(",")))
        if max(indexes) >= len(lights) or len(set(indexes)) != len(indexes):
            raise ValueError("invalid button indexes")
        buttons.append(tuple(int(i in indexes) for i in range(len(lights))))
    if not re.fullmatch(r"\{[0-9]+(?:,[0-9]+)*\}", tokens[-1]):
        raise ValueError("invalid joltage")
    target = tuple(map(int, tokens[-1][1:-1].split(",")))
    if len(target) != len(lights) or max(target) > 1_000_000_000:
        raise ValueError("joltage dimensions or bounds")
    return lights, buttons, target


def minimum(lights, buttons, target, joltage):
    # shortcut: subsets are exponential in buttons, use a different exact search above 20.
    states = {(0,) * len(lights): 0}
    for button in buttons:
        added = {}
        for state, cost in states.items():
            next_state = tuple(a + b for a, b in zip(state, button))
            added[next_state] = min(added.get(next_state, cost + 1), cost + 1)
        for state, cost in added.items():
            states[state] = min(states.get(state, cost), cost)
    groups = {}
    for state, cost in states.items():
        parity = tuple(v % 2 for v in state)
        groups.setdefault(parity, []).append((state, cost))
    if not joltage:
        return min((cost for _, cost in groups.get(lights, [])), default=-1)

    @cache
    def search(goal):
        if not any(goal):
            return 0
        best = None
        for state, cost in groups.get(tuple(v % 2 for v in goal), []):
            if all(s <= t for s, t in zip(state, goal)):
                remainder = tuple((t - s) // 2 for s, t in zip(state, goal))
                rest = search(remainder)
                if rest >= 0:
                    candidate = cost + 2 * rest
                    best = candidate if best is None else min(best, candidate)
        return -1 if best is None else best

    return search(target)


def solve(source, joltage=False):
    lines = source.strip().splitlines()
    if not 1 <= len(lines) <= 10000:
        raise ValueError("expected 1..10000 machines")
    total = 0
    for line in lines:
        result = minimum(*parse(line), joltage)
        if result < 0:
            raise ValueError("infeasible machine")
        total += result
    return total


def self_test():
    assert solve(SAMPLE) == 7 and solve(SAMPLE, True) == 33
    assert (
        solve("[##] (0) (1) (0,1) {1000000000,1000000000}", True) == 1000000000
    )
    assert solve("[.] (0) (0) {0}", True) == 0
    assert minimum(*parse("[##] (0,1) {1,2}"), True) == -1
    assert minimum(*parse("[.#] (0) {0,0}"), False) == -1
    assert solve("[#] (0) (0) (0) {7}") == 1
    assert solve("[#] (0) (0) (0) {7}", True) == 7
