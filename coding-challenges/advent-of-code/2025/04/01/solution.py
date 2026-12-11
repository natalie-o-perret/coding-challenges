from pathlib import Path


def neighbours(point: tuple[int, int]):
    x, y = point
    return ((x + dx, y + dy) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dx or dy)


def accessible_rolls(source: str, repeat: bool) -> int:
    rows = [row.rstrip("\r") for row in source.rstrip("\r\n").split("\n")]
    if not rows[0] or any(
        len(row) != len(rows[0]) or set(row) - {".", "@"} for row in rows
    ):
        raise ValueError("Expected a nonempty rectangular grid of . and @")
    rolls = {(x, y) for y, row in enumerate(rows) for x, cell in enumerate(row) if cell == "@"}
    pending = [point for point in rolls if sum(n in rolls for n in neighbours(point)) < 4]
    if not repeat:
        return len(pending)
    removed = 0
    while pending:
        point = pending.pop()
        if point not in rolls:
            continue
        rolls.remove(point)
        removed += 1
        for near in neighbours(point):
            if near in rolls and sum(n in rolls for n in neighbours(near)) < 4:
                pending.append(near)
    return removed


assert accessible_rolls("@@@\n@@@\n@@@", False) == 4
assert accessible_rolls("@@@\n@@@\n@@@", True) == 9
assert accessible_rolls("@@@@\n@@@@\n@@@@\n@@@@", True) == 4
assert accessible_rolls("@..\n.@.\n..@", True) == 3
assert accessible_rolls(".", True) == 0
assert accessible_rolls("@", False) == 1

print("Python:", accessible_rolls(Path("../input.txt").read_text(), False))
