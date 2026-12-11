from collections import deque


def solve(source, part):
    grid = source.splitlines()
    w = len(grid[0])
    assert all(len(row) == w for row in grid)
    start = end = None
    heights = {}
    for y, row in enumerate(grid):
        for x, c in enumerate(row):
            if c == "S":
                start = x, y
                c = "a"
            elif c == "E":
                end = x, y
                c = "z"
            assert "a" <= c <= "z"
            heights[x, y] = ord(c) - ord("a")
    assert start is not None and end is not None
    queue, seen = deque([(end, 0)]), {end}
    while queue:
        (x, y), distance = queue.popleft()
        if (x, y) == start if part == 1 else heights[x, y] == 0:
            return distance
        for p in [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]:
            if p in heights and p not in seen and heights[p] >= heights[x, y] - 1:
                seen.add(p)
                queue.append((p, distance + 1))
    raise ValueError("unreachable end")
