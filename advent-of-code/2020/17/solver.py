from collections import Counter
from itertools import product


def solve(source, dimensions, cycles=6):
    lines = source.strip().splitlines()
    if (
        dimensions not in (3, 4)
        or cycles < 0
        or not lines
        or not lines[0]
        or any(len(r) != len(lines[0]) or set(r) - set(".#") for r in lines)
    ):
        raise ValueError("Invalid Conway grid")
    active = {
        (x, y) + (0,) * (dimensions - 2)
        for y, row in enumerate(lines)
        for x, c in enumerate(row)
        if c == "#"
    }
    offsets = [d for d in product((-1, 0, 1), repeat=dimensions) if any(d)]
    for _ in range(cycles):
        counts = Counter(
            tuple(a + b for a, b in zip(p, delta)) for p in active for delta in offsets
        )
        active = {
            p for p, count in counts.items() if count == 3 or count == 2 and p in active
        }
    return len(active)


assert solve(".#.\n..#\n###", 3) == 112
assert solve(".#.\n..#\n###", 4) == 848
assert solve("#", 4) == 0
