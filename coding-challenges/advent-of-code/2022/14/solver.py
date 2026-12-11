from itertools import pairwise


def solve(source, part):
    blocked = set()
    for line in source.splitlines():
        points = [tuple(map(int, p.split(","))) for p in line.split(" -> ")]
        for (x, y), (a, b) in pairwise(points):
            assert x == a or y == b
            dx, dy = (a > x) - (a < x), (b > y) - (b < y)
            blocked.add((x, y))
            while (x, y) != (a, b):
                x, y = x + dx, y + dy
                blocked.add((x, y))
    floor = max(y for _, y in blocked) + 2
    count = 0
    while (500, 0) not in blocked:
        x, y = 500, 0
        while True:
            if part == 1 and y >= floor - 1:
                return count
            target = next(
                (
                    (a, y + 1)
                    for a in (x, x - 1, x + 1)
                    if y + 1 < floor and (a, y + 1) not in blocked
                ),
                None,
            )
            if target is None:
                blocked.add((x, y))
                count += 1
                break
            x, y = target
    return count
