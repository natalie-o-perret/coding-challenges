from pathlib import Path


def solve(source):
    rows = source.replace("\r\n", "\n").rstrip("\n").split("\n")
    if not rows[0] or any(len(r) != len(rows[0]) for r in rows):
        raise ValueError("expected a rectangular manifold")
    starts = [(y, x) for y, r in enumerate(rows) for x, c in enumerate(r) if c == "S"]
    if len(starts) != 1 or any(c not in ".^S" for r in rows for c in r):
        raise ValueError("expected one start and only . ^ S")
    y, x = starts[0]
    beams, escaped = [0] * len(rows[0]), 0
    beams[x] = 1
    for row in rows[y + 1 :]:
        following = [0] * len(row)
        for col, count in enumerate(beams):
            destinations = (col - 1, col + 1) if row[col] == "^" else (col,)
            for dest in destinations:
                if 0 <= dest < len(row):
                    following[dest] += count
                else:
                    escaped += count
        beams = following
    return escaped + sum(beams)


assert solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n") == 6
assert solve("S\n^\n^\n") == 2
assert solve("S.\n^.\n") == 2
print(f"Python: {solve(Path('../input.txt').read_text())}")
