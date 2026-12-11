import re


def trajectories(source):
    match = re.fullmatch(
        r"\s*target area: x=(-?\d+)\.\.(-?\d+),\s*y=(-?\d+)\.\.(-?\d+)\s*", source
    )
    if not match:
        raise ValueError("invalid target")
    xlo, xhi, ylo, yhi = map(int, match.groups())
    if xlo > xhi or ylo > yhi:
        raise ValueError("reversed target bounds")
    hits, tails = {}, {}
    for initial in range(min(xlo, 0), max(xhi, 0) + 1):
        x, velocity, time = 0, initial, 0
        while True:
            time += 1
            x += velocity
            velocity -= (velocity > 0) - (velocity < 0)
            if xlo <= x <= xhi:
                hits.setdefault(time, set()).add(initial)
                if velocity == 0:
                    tails[initial] = time
            if velocity == 0 or velocity > 0 and x > xhi or velocity < 0 and x < xlo:
                break
    if tails and ylo <= 0 <= yhi:
        raise ValueError("infinitely many hitting velocities and unbounded height")
    # A nonzero y hit has t dividing 2*y, which bounds all persistent-x hits.
    limit = 2 * max(abs(ylo), abs(yhi)) if tails else max(hits, default=0)
    pairs = set()
    for time in range(1, limit + 1):
        horizontal = hits.get(time, set()) | {
            velocity for velocity, start in tails.items() if start <= time
        }
        offset = time * (time - 1) // 2
        low = -(-(ylo + offset) // time)
        high = (yhi + offset) // time
        for vx in horizontal:
            pairs.update((vx, vy) for vy in range(low, high + 1))
    if not pairs:
        raise ValueError("no hitting velocity")
    return max(vy * (vy + 1) // 2 if vy > 0 else 0 for _, vy in pairs), len(pairs)


def solve(source, part):
    return trajectories(source)[part - 1]
