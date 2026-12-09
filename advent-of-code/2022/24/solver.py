from collections import deque
from math import lcm


def solve(source, part):
    grid = source.splitlines()
    h, w = len(grid) - 2, len(grid[0]) - 2
    assert h > 0 and w > 0 and all(len(row) == w + 2 for row in grid)
    start, end = (grid[0].index(".") - 1, -1), (grid[-1].index(".") - 1, h)
    period = lcm(h, w)
    hazards = []
    for y, row in enumerate(grid[1:-1]):
        for x, c in enumerate(row[1:-1]):
            if c in "><v^":
                dx, dy = {">": (1, 0), "<": (-1, 0), "v": (0, 1), "^": (0, -1)}[c]
                hazards.append((x, y, dx, dy))
    blocked = [
        {((x + dx * t) % w, (y + dy * t) % h) for x, y, dx, dy in hazards}
        for t in range(period)
    ]

    def travel(a, b, time):
        queue, seen = deque([(a, time)]), {(a, time % period)}
        while queue:
            (x, y), t = queue.popleft()
            if (x, y) == b:
                return t
            t += 1
            for p in [(x, y), (x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]:
                if (
                    (p == a or p == b or 0 <= p[0] < w and 0 <= p[1] < h)
                    and p not in blocked[t % period]
                    and (p, t % period) not in seen
                ):
                    seen.add((p, t % period))
                    queue.append((p, t))
        raise ValueError("unreachable endpoint")

    first = travel(start, end, 0)
    return first if part == 1 else travel(start, end, travel(end, start, first))
