def solve(source, part):
    grid = [[int(c) for c in row] for row in source.splitlines()]
    h, w = len(grid), len(grid[0])
    assert all(len(row) == w for row in grid)
    visible, best = 0, 0
    for y in range(h):
        for x in range(w):
            score, seen = 1, False
            for dx, dy in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
                a, b, distance = x + dx, y + dy, 0
                while 0 <= a < w and 0 <= b < h:
                    distance += 1
                    if grid[b][a] >= grid[y][x]:
                        break
                    a, b = a + dx, b + dy
                else:
                    seen = True
                score *= distance
            visible += seen
            best = max(best, score)
    return visible if part == 1 else best
