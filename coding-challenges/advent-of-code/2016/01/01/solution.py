from pathlib import Path
import re


def solve(source, part):
    x = y = direction = 0
    visited = {(0, 0)}
    first = None
    for token in source.strip().split(","):
        token = token.strip()
        if not re.fullmatch(r"[LR][0-9]+", token):
            raise ValueError("invalid turn")
        direction = (direction + (1 if token[0] == "R" else -1)) % 4
        dx, dy = [(0, 1), (1, 0), (0, -1), (-1, 0)][direction]
        for _ in range(int(token[1:])):
            x, y = x + dx, y + dy
            if (x, y) in visited and first is None:
                first = abs(x) + abs(y)
            visited.add((x, y))
    if part == 2 and first is None:
        raise ValueError("no repeated location")
    return str(abs(x) + abs(y) if part == 1 else first)


assert solve("R8, R4, R4, R8", 1) == "8"
print("Python: " + solve(Path("../input.txt").read_text(), 1))
