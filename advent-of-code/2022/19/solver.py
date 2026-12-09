import re
from functools import cache
from math import prod


def geodes(costs, minutes):
    caps = tuple(max(c[i] for c in costs) for i in range(3))

    @cache
    def search(time, stock, robots):
        result = robots[3] * time
        for kind in (3, 2, 1, 0):
            if kind < 3 and robots[kind] >= caps[kind]:
                continue
            wait = 0
            for i in range(3):
                missing = costs[kind][i] - stock[i]
                if missing > 0:
                    if not robots[i]:
                        break
                    wait = max(wait, (missing + robots[i] - 1) // robots[i])
            else:
                left = time - wait - 1
                if left <= 0:
                    continue
                bots = list(robots)
                bots[kind] += 1
                if (
                    robots[3] * (wait + 1) + bots[3] * left + left * (left - 1) // 2
                    <= result
                ):
                    continue
                resources = tuple(
                    min(
                        stock[i] + robots[i] * (wait + 1) - costs[kind][i],
                        max(0, caps[i] * left - bots[i] * (left - 1)),
                    )
                    for i in range(3)
                )
                result = max(
                    result,
                    robots[3] * (wait + 1) + search(left, resources, tuple(bots)),
                )
        return result

    return search(minutes, (0, 0, 0), (1, 0, 0, 0))


def solve(source, part):
    blueprints = []
    for line in source.splitlines():
        values = list(map(int, re.findall(r"\d+", line)))
        assert len(values) == 7
        number, a, b, c, d, e, f = values
        blueprints.append((number, [(a, 0, 0), (b, 0, 0), (c, d, 0), (e, 0, f)]))
    if part == 1:
        return sum(i * geodes(c, 24) for i, c in blueprints)
    return prod(geodes(c, 32) for _, c in blueprints[:3])
