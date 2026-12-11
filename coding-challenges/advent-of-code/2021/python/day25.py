def solve(source, part):
    rows = source.split()
    if not rows or any(
        len(row) != len(rows[0]) or set(row) - {".", ">", "v"} for row in rows
    ):
        raise ValueError("invalid cucumber grid")
    width, height = len(rows[0]), len(rows)
    east = {
        (x, y)
        for y, row in enumerate(rows)
        for x, value in enumerate(row)
        if value == ">"
    }
    south = {
        (x, y)
        for y, row in enumerate(rows)
        for x, value in enumerate(row)
        if value == "v"
    }
    seen = set()
    number = 0
    while True:
        state = (frozenset(east), frozenset(south))
        if state in seen:
            raise ValueError("cucumbers move forever")
        seen.add(state)
        occupied = east | south
        new_east = {
            ((x + 1) % width, y) if ((x + 1) % width, y) not in occupied else (x, y)
            for x, y in east
        }
        occupied = new_east | south
        new_south = {
            (x, (y + 1) % height) if (x, (y + 1) % height) not in occupied else (x, y)
            for x, y in south
        }
        number += 1
        if new_east == east and new_south == south:
            return number
        east, south = new_east, new_south
