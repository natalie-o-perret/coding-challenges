import re
from collections import Counter


def solve(source, part):
    counts = Counter()
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(r"\s*(-?\d+),(-?\d+)\s*->\s*(-?\d+),(-?\d+)\s*", line)
        if not match:
            raise ValueError("invalid vent segment")
        x, y, end_x, end_y = map(int, match.groups())
        dx, dy = end_x - x, end_y - y
        if dx and dy:
            if part == 1:
                continue
            if abs(dx) != abs(dy):
                raise ValueError("diagonals must be 45 degrees")
        length = max(abs(dx), abs(dy))
        sx, sy = (dx > 0) - (dx < 0), (dy > 0) - (dy < 0)
        for step in range(length + 1):
            counts[x + sx * step, y + sy * step] += 1
    return sum(value >= 2 for value in counts.values())
