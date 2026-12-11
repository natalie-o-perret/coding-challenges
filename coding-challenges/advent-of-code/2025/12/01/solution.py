from functools import cache
from pathlib import Path
import re


def orientations(cells):
    result = set()
    for flipped in (False, True):
        shape = [(x, -y if flipped else y) for x, y in cells]
        for _ in range(4):
            left = min(x for x, _ in shape)
            top = min(y for _, y in shape)
            result.add(tuple(sorted((x - left, y - top) for x, y in shape)))
            shape = [(-y, x) for x, y in shape]
    return result


def fits(shapes, width, height, counts):
    if width <= 0 or height <= 0 or len(counts) != len(shapes) or min(counts) < 0:
        raise ValueError("invalid region")
    # Keep the search frontier on the shorter side.
    width, height = min(width, height), max(width, height)
    area = sum(len(shape) * count for shape, count in zip(shapes, counts))
    if area > width * height:
        return False
    side = max(max(max(x, y) + 1 for x, y in shape) for shape in shapes)
    # Separate bounding squares prove a fit without making assumptions about gaps.
    if sum(counts) <= (width // side) * (height // side):
        return True
    by_cell = [[] for _ in range(width * height)]
    for index, shape in enumerate(shapes):
        if not counts[index]:
            continue
        placements = set()
        for variant in orientations(shape):
            w = max(x for x, _ in variant) + 1
            h = max(y for _, y in variant) + 1
            for y in range(height - h + 1):
                for x in range(width - w + 1):
                    mask = sum(1 << ((y + dy) * width + x + dx) for dx, dy in variant)
                    placements.add(mask)
        if not placements:
            return False
        for mask in sorted(placements):
            for cell in range(width * height):
                if mask >> cell & 1:
                    by_cell[cell].append((index, mask))
    full = (1 << (width * height)) - 1

    @cache
    def pack(blocked, remaining, slack):
        if not any(remaining):
            return True
        free = full ^ blocked
        if not free:
            return False
        bit = free & -free
        cell = bit.bit_length() - 1
        for index, mask in by_cell[cell]:
            if remaining[index] and not blocked & mask:
                next_counts = list(remaining)
                next_counts[index] -= 1
                if pack(blocked | mask, tuple(next_counts), slack):
                    return True
        # The first undecided cell is either covered by a present or left empty.
        return slack > 0 and pack(blocked | bit, remaining, slack - 1)

    return pack(0, tuple(counts), width * height - area)


def solve(source):
    shapes = []
    regions = []
    for block in re.split(r"\n\s*\n", source.strip().replace("\r", "")):
        lines = block.splitlines()
        if re.fullmatch(r"\d+:", lines[0]):
            if int(lines[0][:-1]) != len(shapes) or len(lines) < 2:
                raise ValueError("invalid shape index")
            rows = lines[1:]
            if any(len(row) != len(rows[0]) or set(row) - {"#", "."} for row in rows):
                raise ValueError("invalid shape")
            cells = [(x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "#"]
            if not cells:
                raise ValueError("empty shape")
            left, top = min(x for x, _ in cells), min(y for _, y in cells)
            shapes.append([(x - left, y - top) for x, y in cells])
        else:
            regions.extend(lines)
    if not shapes:
        raise ValueError("missing shapes")
    total = 0
    for line in regions:
        match = re.fullmatch(r"(\d+)x(\d+):\s*(\d+(?:\s+\d+)*)", line.strip())
        if not match:
            raise ValueError("invalid region")
        width, height = map(int, match.groups()[:2])
        total += fits(shapes, width, height, list(map(int, match[3].split())))
    return total


if __name__ == "__main__":
    cup = [(0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 2), (2, 2)]
    assert fits([cup], 4, 4, [2])
    assert not fits([cup], 3, 5, [2])
    assert fits([[(0, 0), (1, 0), (2, 0)]], 1, 3, [1])
    assert len(orientations([(0, 0), (0, 1), (0, 2), (1, 2)])) == 8
    assert solve("0:\n##\n\n2x2: 2\n1x3: 2\n") == 1
    print(f"Python: {solve(Path('../input.txt').read_text())}")
