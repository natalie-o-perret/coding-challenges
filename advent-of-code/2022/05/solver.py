import re


def solve(source, part):
    drawing, moves = source.rstrip("\n").split("\n\n")
    rows = drawing.splitlines()
    positions = [m.start() for m in re.finditer(r"\d+", rows[-1])]
    stacks = [
        [row[i] for row in reversed(rows[:-1]) if i < len(row) and row[i] != " "]
        for i in positions
    ]
    for line in moves.splitlines():
        match = re.fullmatch(r"move (\d+) from (\d+) to (\d+)", line)
        assert match
        n, a, b = map(int, match.groups())
        a, b = a - 1, b - 1
        assert 0 <= a < len(stacks) and 0 <= b < len(stacks) and n <= len(stacks[a])
        if n and a != b:
            cargo = stacks[a][-n:]
            del stacks[a][-n:]
            stacks[b].extend(cargo[::-1] if part == 1 else cargo)
    assert all(stacks)
    return "".join(s[-1] for s in stacks)
