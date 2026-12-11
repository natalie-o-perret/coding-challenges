from functools import cmp_to_key
from math import gcd


def parse_map(text):
    rows = text.strip().splitlines()
    if not rows or not rows[0] or any(len(row) != len(rows[0]) or set(row) - {".", "#"} for row in rows):
        raise ValueError("invalid asteroid map")
    return [(x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "#"]


def direction(a, b):
    dx, dy = b[0] - a[0], b[1] - a[1]
    scale = gcd(dx, dy)
    return dx // scale, dy // scale


def station(points):
    return max(points, key=lambda a: len({direction(a, b) for b in points if a != b}))


def clockwise(a, b):
    half = lambda d: 0 if d[0] > 0 or d[0] == 0 and d[1] < 0 else 1
    if half(a) != half(b):
        return half(a) - half(b)
    cross = a[0] * b[1] - a[1] * b[0]
    return -(cross > 0) + (cross < 0)


def vaporize(points, base, target):
    rays = {}
    for point in points:
        if point != base:
            rays.setdefault(direction(base, point), []).append(point)
    for ray in rays.values():
        ray.sort(key=lambda p: (p[0] - base[0]) ** 2 + (p[1] - base[1]) ** 2, reverse=True)
    directions = sorted(rays, key=cmp_to_key(clockwise))
    count = 0
    while any(rays.values()):
        for d in directions:
            if rays[d]:
                point = rays[d].pop()
                count += 1
                if count == target:
                    return 100 * point[0] + point[1]
    raise ValueError("not enough asteroids")


def solve(text, part):
    points = parse_map(text)
    base = station(points)
    return len({direction(base, b) for b in points if b != base}) if part == 1 else vaporize(points, base, 200)


def check():
    assert solve(".#..#\n.....\n#####\n....#\n...##", 1) == 8
    assert vaporize([(1, 1), (1, 0), (2, 1), (1, 2), (0, 1), (1, 3)], (1, 1), 5) == 103
    assert vaporize([(0, 0), (2000000000, -1999999999), (1999999999, -1999999998)], (0, 0), 1) == 198000000001
    return True
