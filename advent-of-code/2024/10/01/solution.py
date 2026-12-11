from pathlib import Path


def solve(source, ratings=False):
    rows = source.splitlines()
    if not rows or not rows[0] or any(len(row) != len(rows[0]) or not row.isascii() or not row.isdigit() for row in rows):
        raise ValueError("Invalid height map")
    grid = {(x, y): int(c) for y, row in enumerate(rows) for x, c in enumerate(row)}
    ends, paths = {}, {}
    for height in range(9, -1, -1):
        for (x, y), h in grid.items():
            if h != height:
                continue
            neighbours = [(x + dx, y + dy) for dx, dy in [(1, 0), (-1, 0), (0, 1), (0, -1)] if grid.get((x + dx, y + dy)) == h + 1]
            ends[x, y] = {(x, y)} if h == 9 else set().union(*(ends[q] for q in neighbours))
            paths[x, y] = 1 if h == 9 else sum(paths[q] for q in neighbours)
    return sum(paths[p] if ratings else len(ends[p]) for p, h in grid.items() if h == 0)


assert solve("0123456789") == 1
assert solve("0123456789", True) == 1
assert solve("000") == 0
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
