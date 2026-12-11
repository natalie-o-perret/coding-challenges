DIRECTIONS = {
    "e": (1, 0),
    "w": (-1, 0),
    "ne": (1, -1),
    "nw": (0, -1),
    "se": (0, 1),
    "sw": (-1, 1),
}


def solve(source, part, days=100):
    black = set()
    lines = source.splitlines()
    if not lines or days < 0:
        raise ValueError("Expected tile paths and nonnegative days")
    for line in lines:
        if not line:
            raise ValueError("Empty tile path")
        x = y = i = 0
        while i < len(line):
            width = 1 if line[i] in "ew" else 2
            direction = line[i : i + width]
            if direction not in DIRECTIONS:
                raise ValueError("Invalid hex direction")
            dx, dy = DIRECTIONS[direction]
            x, y, i = x + dx, y + dy, i + width
        if (x, y) in black:
            black.remove((x, y))
        else:
            black.add((x, y))
    if part == 2:
        for _ in range(days):
            counts = {}
            for x, y in black:
                for dx, dy in DIRECTIONS.values():
                    tile = (x + dx, y + dy)
                    counts[tile] = counts.get(tile, 0) + 1
            black = {
                tile for tile, n in counts.items() if n == 2 or n == 1 and tile in black
            }
    return len(black)


def check():
    assert solve("esew\nnwwswee", 1) == 2
    assert solve("e\ne", 1) == 0
    assert solve("e\nw", 2, 1) == 1
    assert solve("e", 2, 1) == 0
