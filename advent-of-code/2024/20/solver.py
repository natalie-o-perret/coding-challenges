from collections import deque


def solve(text, radius, saving=100):
    rows = text.splitlines()
    assert rows and all(len(r) == len(rows[0]) for r in rows)
    assert all(c in "#.SE" for row in rows for c in row)
    cells = {
        (x, y): c for y, row in enumerate(rows) for x, c in enumerate(row) if c != "#"
    }

    def endpoint(c):
        points = [p for p, v in cells.items() if v == c]
        assert len(points) == 1
        return points[0]

    def distances(start):
        d, q = {start: 0}, deque([start])
        while q:
            x, y = q.popleft()
            for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if p in cells and p not in d:
                    d[p] = d[x, y] + 1
                    q.append(p)
        return d

    start, end = endpoint("S"), endpoint("E")
    ds, de = distances(start), distances(end)
    assert end in ds, "No route"
    return sum(
        ds[end] - (d + abs(dx) + abs(dy) + de.get((x + dx, y + dy), 10**30)) >= saving
        for (x, y), d in ds.items()
        for dx in range(-radius, radius + 1)
        for dy in range(-radius + abs(dx), radius - abs(dx) + 1)
        if dx or dy
    )
