from pathlib import Path


def solve(source):
    rows = source.replace("\r\n", "\n").rstrip("\n").split("\n")
    if not rows[0] or any(len(r) != len(rows[0]) for r in rows):
        raise ValueError("expected a rectangular manifold")
    starts = [(y, x) for y, r in enumerate(rows) for x, c in enumerate(r) if c == "S"]
    if len(starts) != 1 or any(c not in ".^S" for r in rows for c in r):
        raise ValueError("expected one start and only . ^ S")
    y, x = starts[0]
    beams, total = {x}, 0
    for row in rows[y + 1 :]:
        following = set()
        for col in beams:
            if row[col] == "^":
                total += 1
                following.update(c for c in (col - 1, col + 1) if 0 <= c < len(row))
            else:
                following.add(col)
        beams = following
    return total


assert solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n") == 4
assert solve("S\n^\n^\n") == 1
print(f"Python: {solve(Path('../input.txt').read_text())}")
