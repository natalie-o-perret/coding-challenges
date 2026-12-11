"""Exact tile placement and orientation-independent monster coverage."""

from collections import defaultdict
from math import isqrt, prod


def rotate(grid):
    return tuple("".join(row[x] for row in reversed(grid)) for x in range(len(grid[0])))


def orientations(grid):
    for flipped in (grid, tuple(row[::-1] for row in grid)):
        for _ in range(4):
            yield flipped
            flipped = rotate(flipped)


def parse(source):
    tiles = []
    identifiers = set()
    size = None
    for block in source.strip().replace("\r\n", "\n").split("\n\n"):
        lines = block.splitlines()
        if not lines or not lines[0].startswith("Tile ") or not lines[0].endswith(":"):
            raise ValueError("Expected Tile <positive id>:")
        label = lines[0][5:-1]
        if not label.isascii() or not label.isdecimal() or int(label) <= 0:
            raise ValueError("Invalid tile id")
        identifier = int(label)
        grid = tuple(lines[1:])
        if identifier in identifiers or len(grid) < 3:
            raise ValueError("Duplicate id or tile smaller than 3")
        if any(len(row) != len(grid) or set(row) - {".", "#"} for row in grid):
            raise ValueError("Tiles must be square . and # grids")
        if size is not None and size != len(grid):
            raise ValueError("Tiles must have equal dimensions")
        size = len(grid)
        identifiers.add(identifier)
        tiles.append((identifier, grid))
    width = isqrt(len(tiles))
    if not tiles or width * width != len(tiles):
        raise ValueError("Expected a square number of tiles")
    return tiles, width


def arrange(source):
    tiles, width = parse(source)
    variants = []
    by_top, by_left = defaultdict(list), defaultdict(list)
    for tile, (identifier, grid) in enumerate(tiles):
        for image in orientations(grid):
            variant = (
                tile,
                identifier,
                image,
                image[0],
                image[-1],
                "".join(row[0] for row in image),
                "".join(row[-1] for row in image),
            )
            index = len(variants)
            variants.append(variant)
            by_top[variant[3]].append(index)
            by_left[variant[5]].append(index)
    placed, used = [], set()

    def search():
        position = len(placed)
        if position == len(tiles):
            return True
        top = placed[position - width][4] if position >= width else None
        left = placed[-1][6] if position % width else None
        candidates = (
            by_left[left]
            if left is not None
            else by_top[top]
            if top is not None
            else range(len(variants))
        )
        for index in candidates:
            variant = variants[index]
            if variant[0] in used or (top is not None and variant[3] != top):
                continue
            used.add(variant[0])
            placed.append(variant)
            if search():
                return True
            placed.pop()
            used.remove(variant[0])
        return False

    if not search():
        raise ValueError("No complete tile arrangement")
    return placed, width


MONSTER = tuple(
    (y, x)
    for y, row in enumerate(
        ("                  # ", "#    ##    ##    ###", " #  #  #  #  #  #   ")
    )
    for x, cell in enumerate(row)
    if cell == "#"
)


def monster_cells(grid):
    covered = set()
    for y in range(len(grid) - 2):
        for x in range(len(grid[0]) - 19):
            cells = {(y + dy, x + dx) for dy, dx in MONSTER}
            if all(grid[row][column] == "#" for row, column in cells):
                covered.update(cells)
    return covered


def roughness(grid):
    total = sum(row.count("#") for row in grid)
    return total - max(len(monster_cells(image)) for image in orientations(grid))


def solve(source, part):
    placed, width = arrange(source)
    if part == 1:
        return prod(
            placed[index][1]
            for index in (0, width - 1, len(placed) - width, len(placed) - 1)
        )
    if part != 2:
        raise ValueError("Part must be 1 or 2")
    size = len(placed[0][2])
    image = tuple(
        "".join(placed[row * width + column][2][y][1:-1] for column in range(width))
        for row in range(width)
        for y in range(1, size - 1)
    )
    return roughness(image)


def check():
    tiny = "\n\n".join(f"Tile {i}:\n...\n.#.\n..." for i in range(1, 5))
    assert solve(tiny, 1) == 24
    assert solve(tiny, 2) == 4
    grid = ("#..", ".##")
    assert list(orientations(grid))[3] == rotate(rotate(rotate(grid)))
    assert rotate(rotate(rotate(rotate(grid)))) == grid
    overlap = set(MONSTER) | {(y, x + 1) for y, x in MONSTER}
    image = tuple(
        "".join("#" if (y, x) in overlap else "." for x in range(21)) for y in range(3)
    )
    assert monster_cells(image) == overlap
    assert roughness(image) == 0
