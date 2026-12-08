import re
from pathlib import Path


def solve(source):
    lights = [0] * (1000 * 1000)
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(
            r"(turn on|turn off|toggle) ([0-9]+),([0-9]+) through ([0-9]+),([0-9]+)",
            line.strip(),
        )
        if not match:
            raise ValueError(f"Invalid instruction: {line}")
        operation = match[1]
        x1, y1, x2, y2 = map(int, match.groups()[1:])
        if not (0 <= x1 <= x2 < 1000 and 0 <= y1 <= y2 < 1000):
            raise ValueError(f"Invalid rectangle: {line}")
        for y in range(y1, y2 + 1):
            for index in range(y * 1000 + x1, y * 1000 + x2 + 1):
                if operation == "turn off":
                    lights[index] = max(0, lights[index] - 1)
                else:
                    lights[index] += 2 if operation == "toggle" else 1
    return sum(lights)


assert solve("turn on 0,0 through 0,0") == 1
assert solve("toggle 0,0 through 999,999") == 2_000_000
assert solve("turn off 0,0 through 999,999") == 0
assert (
    solve(
        "turn on 999,999 through 999,999\nturn off 999,999 through 999,999\nturn off 999,999 through 999,999"
    )
    == 0
)
assert solve("") == 0

print(f"Python: {solve(Path('../input.txt').read_text())}")
