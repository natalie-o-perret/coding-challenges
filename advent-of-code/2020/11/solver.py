def solve(source, part):
    grid = source.strip().splitlines()
    if (
        not grid
        or not grid[0]
        or any(len(r) != len(grid[0]) or set(r) - set(".L#") for r in grid)
    ):
        raise ValueError("Invalid seating grid")
    h, w = len(grid), len(grid[0])
    seats = {(y, x) for y in range(h) for x in range(w) if grid[y][x] != "."}
    occupied = {(y, x) for y, x in seats if grid[y][x] == "#"}
    neighbours = {}
    for y, x in seats:
        visible = []
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dy == dx == 0:
                    continue
                ny, nx = y + dy, x + dx
                while 0 <= ny < h and 0 <= nx < w:
                    if (ny, nx) in seats:
                        visible.append((ny, nx))
                        break
                    if part == 1:
                        break
                    ny, nx = ny + dy, nx + dx
        neighbours[y, x] = visible
    while True:
        updated = {
            s
            for s in seats
            if (
                sum(n in occupied for n in neighbours[s]) < (4 if part == 1 else 5)
                if s in occupied
                else not any(n in occupied for n in neighbours[s])
            )
        }
        if updated == occupied:
            return len(occupied)
        occupied = updated


SAMPLE = "L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL"
assert solve(SAMPLE, 1) == 37
assert solve(SAMPLE, 2) == 26
assert solve("...", 2) == 0
