def step(grid):
    height, width = len(grid), len(grid[0])
    flashed, queue = set(), []
    for y in range(height):
        for x in range(width):
            grid[y][x] += 1
            if grid[y][x] > 9:
                queue.append((x, y))
    for x, y in queue:
        if (x, y) in flashed:
            continue
        flashed.add((x, y))
        for b in range(max(0, y - 1), min(height, y + 2)):
            for a in range(max(0, x - 1), min(width, x + 2)):
                if (a, b) not in flashed:
                    grid[b][a] += 1
                    if grid[b][a] > 9:
                        queue.append((a, b))
    for x, y in flashed:
        grid[y][x] = 0
    return len(flashed)


def solve(source, part):
    rows = source.split()
    if not rows or any(
        len(row) != len(rows[0]) or not row.isascii() or not row.isdigit()
        for row in rows
    ):
        raise ValueError("invalid energy grid")
    grid = [list(map(int, row)) for row in rows]
    if part == 1:
        return sum(step(grid) for _ in range(100))
    seen = set()
    number = 0
    while True:
        state = tuple(map(tuple, grid))
        if state in seen:
            raise ValueError("grid never synchronises")
        seen.add(state)
        number += 1
        if step(grid) == len(rows) * len(rows[0]):
            return number
