import re

SAMPLE = "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3"
NOTCH = "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4"
THIN = "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3"
NECK = "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10"


def parse(source):
    lines = source.strip().splitlines()
    if not 2 <= len(lines) <= 2000:
        raise ValueError("expected 2..2000 red tiles")
    points = []
    for line in lines:
        if not re.fullmatch(r"[0-9]+,[0-9]+", line):
            raise ValueError("expected x,y")
        point = tuple(map(int, line.split(",")))
        if max(point) > 1_000_000_000:
            raise ValueError("coordinate exceeds 1000000000")
        points.append(point)
    if len(set(points)) != len(points):
        raise ValueError("duplicate red tile")
    return points


def axis(values):
    values = sorted(set(values))
    result = [values[0] - 1]
    for value in values:
        if value > result[-1] + 1:
            result.append(result[-1] + 1)
        result.append(value)
    return result + [values[-1] + 1]


def outside_prefix(points):
    edges = list(zip(points, points[1:] + points[:1]))
    if len(points) < 4 or any(a[0] != b[0] and a[1] != b[1] for a, b in edges):
        raise ValueError("expected an orthogonal polygon")
    for i, (a, b) in enumerate(edges):
        for j in range(i):
            c, d = edges[j]
            lo = [max(min(a[k], b[k]), min(c[k], d[k])) for k in (0, 1)]
            hi = [min(max(a[k], b[k]), max(c[k], d[k])) for k in (0, 1)]
            if all(lo[k] <= hi[k] for k in (0, 1)):
                adjacent = i == j + 1 or (j == 0 and i == len(edges) - 1)
                if not adjacent or lo != hi:
                    raise ValueError("polygon intersects itself")
    xs, ys = axis(x for x, _ in points), axis(y for _, y in points)
    w, h = len(xs), len(ys)
    if w * h > 4_000_000:
        raise ValueError("compressed grid exceeds 4000000 cells")
    xi, yi = {x: i for i, x in enumerate(xs)}, {y: i for i, y in enumerate(ys)}
    grid = bytearray(w * h)
    for (x, y), (xx, yy) in edges:
        for row in range(min(yi[y], yi[yy]), max(yi[y], yi[yy]) + 1):
            for col in range(min(xi[x], xi[xx]), max(xi[x], xi[xx]) + 1):
                grid[row * w + col] = 1
    # Continuous exterior necks can lie between adjacent integer columns.
    for row, y in enumerate(ys):
        crossings = sorted(
            xi[x]
            for (x, top), (xx, bottom) in edges
            if x == xx and min(top, bottom) <= y < max(top, bottom)
        )
        if len(crossings) % 2:
            raise ValueError("odd scanline crossings")
        for left, right in zip(crossings[::2], crossings[1::2]):
            grid[row * w + left : row * w + right + 1] = b"\x01" * (right - left + 1)
    prefix = [[0] * (w + 1) for _ in range(h + 1)]
    for y in range(h):
        for x in range(w):
            prefix[y + 1][x + 1] = (
                (grid[y * w + x] == 0)
                + prefix[y][x + 1]
                + prefix[y + 1][x]
                - prefix[y][x]
            )
    return xi, yi, prefix


def solve(source, filled=False):
    points = parse(source)
    if filled:
        xi, yi, prefix = outside_prefix(points)
    best = 0
    for i, (x, y) in enumerate(points):
        for xx, yy in points[:i]:
            area = (abs(x - xx) + 1) * (abs(y - yy) + 1)
            if area <= best:
                continue
            if filled:
                left, right = sorted((xi[x], xi[xx]))
                top, bottom = sorted((yi[y], yi[yy]))
                outside = (
                    prefix[bottom + 1][right + 1]
                    - prefix[top][right + 1]
                    - prefix[bottom + 1][left]
                    + prefix[top][left]
                )
                if outside:
                    continue
            best = area
    return best


def self_test():
    assert solve(SAMPLE) == 50 and solve(SAMPLE, True) == 24
    assert solve(NOTCH) == 25 and solve(NOTCH, True) == 10
    assert solve(THIN, True) == 16
    assert solve(NECK) == 121 and solve(NECK, True) == 42
    assert (
        solve("0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000", True)
        == 1000000002000000001
    )
    for bad in ("", "1,2\n1,2", "0,0\n2,2\n2,0\n0,2"):
        try:
            solve(bad, True)
        except ValueError:
            pass
        else:
            raise AssertionError("invalid polygon accepted")
