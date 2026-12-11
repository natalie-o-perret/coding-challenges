from math import prod
from pathlib import Path


def solve(source, count=1000):
    points = []
    for line in source.splitlines():
        parts = line.split(",")
        if len(parts) != 3 or any(
            not p.lstrip("-").isascii() or not p.lstrip("-").isdecimal() for p in parts
        ):
            raise ValueError("expected three integer coordinates")
        point = tuple(map(int, parts))
        if any(abs(x) > 1_000_000_000 for x in point):
            raise ValueError("coordinate exceeds 10^9")
        points.append(point)
    n = len(points)
    # shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
    if not 2 <= n <= 3000:
        raise ValueError("expected 2..3000 junction boxes")
    edges = sorted(
        (sum((a - b) ** 2 for a, b in zip(points[i], points[j])), i, j)
        for i in range(n)
        for j in range(i + 1, n)
    )
    if not 0 <= count <= len(edges):
        raise ValueError("not enough pairs")
    parent, sizes = list(range(n)), [1] * n

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for _, i, j in edges[:count]:
        a, b = root(i), root(j)
        if a != b:
            if sizes[a] < sizes[b]:
                a, b = b, a
            parent[b] = a
            sizes[a] += sizes[b]
    return prod(
        sorted((sizes[i] for i in range(n) if parent[i] == i), reverse=True)[:3]
    )


assert solve("1,0,0\n2,0,0\n4,0,0\n8,0,0\n", 3) == 3
assert solve("1,0,0\n3,0,0\n5,0,0\n7,0,0\n", 2) == 3
assert solve("1,0,0\n4,100,100\n8,0,0\n12,100,100\n", 2) == 4
assert solve("-999999998,0,0\n1,0,0\n1000000000,0,0\n1,1,0\n", 3) == 4
print(f"Python: {solve(Path('../input.txt').read_text())}")
