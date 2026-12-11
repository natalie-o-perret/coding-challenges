import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "common"))
from knot import knot_hash


def region_count(cells):
    cells = set(cells)
    groups = 0
    while cells:
        pending = [cells.pop()]
        groups += 1
        while pending:
            n = pending.pop()
            neighbours = [n - 128, n + 128]
            if n % 128:
                neighbours.append(n - 1)
            if n % 128 < 127:
                neighbours.append(n + 1)
            for other in neighbours:
                if other in cells:
                    cells.remove(other)
                    pending.append(other)
    return groups


def solve(source, part):
    key = source.rstrip("\r\n")
    assert key and "\n" not in key and "\r" not in key
    cells = {
        y * 128 + i * 8 + bit
        for y in range(128)
        for i, byte in enumerate(knot_hash(f"{key}-{y}"))
        for bit in range(8)
        if byte & (128 >> bit)
    }
    return len(cells) if part == 1 else region_count(cells)
