import bisect
import re


def points(source):
    result = []
    for line in source.splitlines():
        if not line.strip():
            continue
        m = re.fullmatch(r"\s*(-?\d+),\s*(-?\d+)\s*", line)
        if not m:
            raise ValueError("Invalid coordinate")
        p = tuple(map(int, m.groups()))
        if any(abs(v) > 1_000_000_000 for v in p):
            raise ValueError("Coordinate out of bounds")
        result.append(p)
    if not result or len(set(result)) != len(result):
        raise ValueError("Expected distinct coordinates")
    return result


def solve(source, part, threshold=10000):
    ps = points(source)
    xs, ys = zip(*ps)
    if part == 1:
        areas, infinite = [0] * len(ps), set()
        for y in range(min(ys), max(ys) + 1):
            for x in range(min(xs), max(xs) + 1):
                ds = [abs(x - px) + abs(y - py) for px, py in ps]
                d = min(ds)
                if ds.count(d) != 1:
                    continue
                i = ds.index(d)
                areas[i] += 1
                if x in (min(xs), max(xs)) or y in (min(ys), max(ys)):
                    infinite.add(i)
        return max((a for i, a in enumerate(areas) if i not in infinite), default=0)
    if threshold <= 0:
        return 0
    mx, my = sorted(xs)[len(ps) // 2], sorted(ys)[len(ps) // 2]
    if sum(abs(x - mx) + abs(y - my) for x, y in ps) >= threshold:
        return 0
    # Outside this margin, the x or y distances alone reach the threshold.
    margin = (threshold - 1) // len(ps)
    xcost = [
        sum(abs(x - p) for p in xs)
        for x in range(min(xs) - margin, max(xs) + margin + 1)
    ]
    ycost = sorted(
        sum(abs(y - p) for p in ys)
        for y in range(min(ys) - margin, max(ys) + margin + 1)
    )
    return sum(bisect.bisect_left(ycost, threshold - c) for c in xcost)
