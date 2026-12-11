def solve(source, part):
    n = int(source.strip())
    assert n > 0
    if part == 1:
        ring = 0
        while (2 * ring + 1) ** 2 < n:
            ring += 1
        return (
            0
            if ring == 0
            else ring + abs(((2 * ring + 1) ** 2 - n) % (2 * ring) - ring)
        )
    cells = {(0, 0): 1}
    x = y = 0
    length = 1
    directions = ((1, 0), (0, 1), (-1, 0), (0, -1))
    while True:
        for d, (dx, dy) in enumerate(directions):
            for _ in range(length):
                x += dx
                y += dy
                value = sum(
                    cells.get((x + ox, y + oy), 0)
                    for ox in (-1, 0, 1)
                    for oy in (-1, 0, 1)
                )
                if value > n:
                    return value
                cells[x, y] = value
            if d % 2:
                length += 1


assert solve("1", 2) == 2
assert solve("12", 2) == 23
assert solve("23", 2) == 25
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 2)}")
