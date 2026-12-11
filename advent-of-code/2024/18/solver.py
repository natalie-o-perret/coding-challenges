from collections import deque


def distance(points, size, prefix):
    blocked = set(points[:prefix])
    if (0, 0) in blocked or (size - 1, size - 1) in blocked:
        return -1
    queue, seen = deque([(0, 0, 0)]), {(0, 0)}
    while queue:
        x, y, d = queue.popleft()
        if (x, y) == (size - 1, size - 1):
            return d
        for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if (
                0 <= p[0] < size
                and 0 <= p[1] < size
                and p not in blocked
                and p not in seen
            ):
                seen.add(p)
                queue.append((*p, d + 1))
    return -1


def solve(text, part, size=71, prefix=1024):
    points = [tuple(map(int, line.split(","))) for line in text.splitlines()]
    assert all(len(p) == 2 and all(0 <= v < size for v in p) for p in points)
    if part == 1:
        return str(distance(points, size, min(prefix, len(points))))
    lo, hi = 0, len(points)
    if distance(points, size, hi) >= 0:
        raise ValueError("No blocking byte")
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if distance(points, size, mid) < 0:
            hi = mid
        else:
            lo = mid
    return ",".join(map(str, points[hi - 1]))
