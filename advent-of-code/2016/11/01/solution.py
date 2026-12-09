from collections import deque
from itertools import combinations
from pathlib import Path
import re


def safe(pairs):
    generators = {g for g, _ in pairs}
    return all(g == m or m not in generators for g, m in pairs)


def solve(text, extra):
    elements = {}
    lines = text.strip().splitlines()
    assert len(lines) == 4
    for floor, line in enumerate(lines):
        assert line.startswith(
            "The " + ["first", "second", "third", "fourth"][floor] + " floor contains "
        )
        for name, kind in re.findall(
            r"([a-z]+)(?:-compatible)? (generator|microchip)", line
        ):
            pair = elements.setdefault(name, [None, None])
            index = int(kind == "microchip")
            assert pair[index] is None
            pair[index] = floor
    pairs = list(map(tuple, elements.values()))
    assert pairs and all(None not in p for p in pairs)
    if extra:
        pairs += [(0, 0), (0, 0)]
    assert safe(pairs), "Unsafe initial state"
    state = (0, tuple(sorted(pairs)))
    seen, queue = {state}, deque([(state, 0)])
    while queue:
        (elevator, pairs), distance = queue.popleft()
        if all(g == m == 3 for g, m in pairs):
            return distance
        items = [
            (i, k) for i, p in enumerate(pairs) for k in (0, 1) if p[k] == elevator
        ]
        for destination in (elevator - 1, elevator + 1):
            if not 0 <= destination < 4:
                continue
            if destination < elevator and not any(min(p) < elevator for p in pairs):
                continue
            for count in (1, 2):
                for cargo in combinations(items, count):
                    moved = list(map(list, pairs))
                    for i, k in cargo:
                        moved[i][k] = destination
                    if safe(moved):
                        state = (destination, tuple(sorted(map(tuple, moved))))
                        if state not in seen:
                            seen.add(state)
                            queue.append((state, distance + 1))
    raise ValueError("No solution")


sample = "The first floor contains a hydrogen-compatible microchip and a lithium-compatible microchip.\nThe second floor contains a hydrogen generator.\nThe third floor contains a lithium generator.\nThe fourth floor contains nothing relevant."
assert solve(sample, False) == 11
print("Python:", solve(Path("../input.txt").read_text(), Path.cwd().name == "02"))
