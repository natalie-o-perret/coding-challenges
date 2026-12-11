import re
from itertools import pairwise


def parse(text):
    points = []
    for line in text.strip().splitlines():
        match = re.fullmatch(
            r"position=<\s*(-?\d+),\s*(-?\d+)>\s+velocity=<\s*(-?\d+),\s*(-?\d+)>",
            line.strip(),
        )
        if not match:
            raise ValueError("Invalid point")
        points.append(tuple(map(int, match.groups())))
    if not points:
        raise ValueError("No points")
    return points


def bounds(points, time):
    xs = [x + vx * time for x, y, vx, vy in points]
    ys = [y + vy * time for x, y, vx, vy in points]
    return min(xs), max(xs), min(ys), max(ys)


def area(points, time):
    x0, x1, y0, y1 = bounds(points, time)
    return (x1 - x0 + 1) * (y1 - y0 + 1)


def alignment(points):
    cuts = {0}
    for p in points:
        for q in points:
            for axis in (0, 1):
                dv = p[axis + 2] - q[axis + 2]
                if dv:
                    t = (q[axis] - p[axis]) // dv
                    if t >= 0:
                        cuts.update((t, t + 1))
    cuts = sorted(cuts)
    candidates = set(cuts)
    # Between crossings the area is quadratic. After the last crossing it grows.
    for lo, hi in pairwise(cuts):
        if hi - lo > 2:
            a0, a1, a2 = (area(points, lo + i) for i in range(3))
            a = (a2 - 2 * a1 + a0) // 2
            b = a1 - a0 - a
            if a > 0:
                vertex = (-b) // (2 * a)
                for offset in (vertex, vertex + 1):
                    candidates.add(max(lo, min(hi, lo + offset)))
    return min(candidates, key=lambda t: (area(points, t), t))


def render(points, time):
    x0, x1, y0, y1 = bounds(points, time)
    occupied = {(x + vx * time, y + vy * time) for x, y, vx, vy in points}
    return "\n".join(
        "".join("#" if (x, y) in occupied else "." for x in range(x0, x1 + 1))
        for y in range(y0, y1 + 1)
    )


def checks():
    assert alignment([(0, 0, 0, 0), (4, 40, -1, -2)]) == 20
    assert render([(0, 0, 0, 0), (4, 40, -1, -2)], 20) == "#...............#"
    assert alignment([(0, 0, 1, 0), (2000000000, 0, -1, 0)]) == 1000000000
    assert alignment([(0, 0, 0, 0), (2, 2, 0, 0)]) == 0
    assert render([(0, 0, 1, 0), (4, 0, -1, 0)], 2) == "#"
    # Exhaustive small horizons also cover plateaus and non-convex area curves.
    for seed in range(40):
        points = [
            (
                (seed * (i + 3)) % 17 - 8,
                (seed + i * 7) % 19 - 9,
                (seed + i) % 5 - 2,
                (seed * 3 + i) % 5 - 2,
            )
            for i in range(4)
        ]
        assert alignment(points) == min(range(100), key=lambda t: (area(points, t), t))
