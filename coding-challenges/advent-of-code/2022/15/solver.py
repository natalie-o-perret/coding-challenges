import re


def sensors(source):
    result = []
    for line in source.splitlines():
        match = re.fullmatch(
            r"Sensor at x=(-?\d+), y=(-?\d+): closest beacon is at x=(-?\d+), y=(-?\d+)",
            line,
        )
        assert match
        x, y, a, b = map(int, match.groups())
        result.append((x, y, abs(x - a) + abs(y - b), a, b))
    return result


def coverage(source, row):
    data = sensors(source)
    intervals = sorted(
        (x - r + abs(y - row), x + r - abs(y - row))
        for x, y, r, _, _ in data
        if abs(y - row) <= r
    )
    merged = []
    for a, b in intervals:
        if merged and a <= merged[-1][1] + 1:
            merged[-1][1] = max(merged[-1][1], b)
        else:
            merged.append([a, b])
    return sum(b - a + 1 for a, b in merged) - sum(
        any(a <= x <= b for a, b in merged)
        for x in {a for _, _, _, a, b in data if b == row}
    )


def distress(source, bound):
    data = sensors(source)
    stack, found = [(0, bound, 0, bound)], None
    while stack:
        a, b, c, d = stack.pop()
        if any(
            max(abs(x - a), abs(x - b)) + max(abs(y - c), abs(y - d)) <= r
            for x, y, r, _, _ in data
        ):
            continue
        intersects = any(
            max(a - x, 0, x - b) + max(c - y, 0, y - d) <= r for x, y, r, _, _ in data
        )
        if not intersects or a == b and c == d:
            assert a == b and c == d and found is None, "distress beacon is not unique"
            found = a, c
        elif b - a >= d - c:
            mid = (a + b) // 2
            stack.extend([(a, mid, c, d), (mid + 1, b, c, d)])
        else:
            mid = (c + d) // 2
            stack.extend([(a, b, c, mid), (a, b, mid + 1, d)])
    assert found is not None, "no distress beacon"
    return found[0] * 4000000 + found[1]


def solve(source, part):
    return coverage(source, 2000000) if part == 1 else distress(source, 4000000)
