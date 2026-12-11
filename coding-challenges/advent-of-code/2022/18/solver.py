from collections import deque


def solve(source, part):
    cubes = {tuple(map(int, line.split(","))) for line in source.splitlines()}
    assert cubes and all(len(c) == 3 for c in cubes)

    def neighbours(p):
        for i in range(3):
            for d in (-1, 1):
                q = list(p)
                q[i] += d
                yield tuple(q)

    if part == 1:
        return sum(q not in cubes for p in cubes for q in neighbours(p))
    low = tuple(min(p[i] for p in cubes) - 1 for i in range(3))
    high = tuple(max(p[i] for p in cubes) + 1 for i in range(3))
    queue, seen, area = deque([low]), {low}, 0
    while queue:
        for q in neighbours(queue.popleft()):
            if q in cubes:
                area += 1
            elif q not in seen and all(low[i] <= q[i] <= high[i] for i in range(3)):
                seen.add(q)
                queue.append(q)
    return area
