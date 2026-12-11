from collections import Counter


def solve(source, part):
    rows = source.split()
    if not rows or any(
        len(row) != len(rows[0]) or not row.isascii() or not row.isdigit()
        for row in rows
    ):
        raise ValueError("invalid height map")
    width, height = len(rows[0]), len(rows)

    def neighbours(x, y):
        return [
            (a, b)
            for a, b in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
            if 0 <= a < width and 0 <= b < height
        ]

    low = {
        (x, y)
        for y in range(height)
        for x in range(width)
        if all(rows[y][x] < rows[b][a] for a, b in neighbours(x, y))
    }
    if part == 1:
        return sum(int(rows[y][x]) + 1 for x, y in low)
    owners, sizes = {}, Counter()
    for level in "012345678":
        for y in range(height):
            for x in range(width):
                if rows[y][x] != level:
                    continue
                targets = (
                    {(x, y)}
                    if (x, y) in low
                    else {
                        owners[a, b] for a, b in neighbours(x, y) if rows[b][a] < level
                    }
                )
                if len(targets) != 1:
                    raise ValueError("location must drain to exactly one low point")
                owners[x, y] = target = targets.pop()
                sizes[target] += 1
    basins = list(sizes.values())
    if len(basins) < 3:
        raise ValueError("fewer than three basins")
    a, b, c = sorted(basins)[-3:]
    return a * b * c
