def trace(line):
    x = y = steps = 0
    visited = {}
    for token in line.split(","):
        if not token or token[0] not in "UDLR" or not token[1:].isdigit():
            raise ValueError("invalid wire segment")
        dx, dy = {"U": (0, 1), "D": (0, -1), "L": (-1, 0), "R": (1, 0)}[token[0]]
        for _ in range(int(token[1:])):
            x, y, steps = x + dx, y + dy, steps + 1
            if (x, y) != (0, 0):
                visited.setdefault((x, y), steps)
    return visited


def solve(text, part):
    lines = text.strip().splitlines()
    if len(lines) != 2:
        raise ValueError("expected two wires")
    a, b = map(trace, lines)
    return min(abs(x) + abs(y) if part == 1 else a[x, y] + b[x, y] for x, y in a.keys() & b.keys())


def check():
    sample = "R8,U5,L5,D3\nU7,R6,D4,L4"
    assert solve(sample, 1) == 6
    assert solve(sample, 2) == 30
    assert trace("R2,L2,R2")[1, 0] == 1
    return True
