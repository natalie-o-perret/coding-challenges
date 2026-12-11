from pathlib import Path


def solve(source):
    points = [
        tuple(map(int, line.split(","))) for line in source.splitlines() if line.strip()
    ]
    assert all(len(p) == 4 for p in points), "Expected four coordinates"
    parent = list(range(len(points)))

    def root(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for i, p in enumerate(points):
        for j in range(i):
            if sum(abs(a - b) for a, b in zip(p, points[j])) <= 3:
                parent[root(i)] = root(j)
    return len({root(i) for i in range(len(points))})


if __name__ == "__main__":
    assert solve("0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0") == 2
    assert solve("") == 0
    print(f"Python: {solve(Path('../input.txt').read_text())}")
