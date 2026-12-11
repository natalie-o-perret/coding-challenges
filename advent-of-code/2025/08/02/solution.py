from pathlib import Path


def solve(source):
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
    parent, sizes, remaining = list(range(n)), [1] * n, n

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for _, i, j in edges:
        a, b = root(i), root(j)
        if a != b:
            if sizes[a] < sizes[b]:
                a, b = b, a
            parent[b] = a
            sizes[a] += sizes[b]
            remaining -= 1
            if remaining == 1:
                return points[i][0] * points[j][0]
    raise ValueError("no joining edge")


assert solve("1,0,0\n2,0,0\n4,0,0\n8,0,0\n") == 32
assert solve("1,0,0\n3,0,0\n5,0,0\n7,0,0\n") == 35
assert solve("-1000000000,0,0\n1000000000,0,0\n") == -(10**18)
assert solve("1,0,0\n4,100,100\n8,0,0\n12,100,100\n") == 4
print(f"Python: {solve(Path('../input.txt').read_text())}")
