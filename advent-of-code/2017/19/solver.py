def trace(source):
    grid = source.splitlines()
    if not grid or grid[0].count("|") != 1:
        raise ValueError("Expected one entrance")
    x, y, dx, dy, steps, letters = grid[0].index("|"), 0, 0, 1, 0, []

    def at(x, y):
        return grid[y][x] if 0 <= y < len(grid) and 0 <= x < len(grid[y]) else " "

    visited = set()
    while at(x, y) != " ":
        state = x, y, dx, dy
        if state in visited:
            raise ValueError("Cyclic path")
        visited.add(state)
        cell = at(x, y)
        if cell.isascii() and cell.isalpha():
            letters.append(cell)
        elif cell == "+":
            turns = [
                (a, b) for a, b in ((dy, dx), (-dy, -dx)) if at(x + a, y + b) != " "
            ]
            if len(turns) != 1:
                raise ValueError("Ambiguous junction")
            dx, dy = turns[0]
        elif cell not in "|-":
            raise ValueError("Invalid path cell")
        x, y, steps = x + dx, y + dy, steps + 1
    return "".join(letters), steps
