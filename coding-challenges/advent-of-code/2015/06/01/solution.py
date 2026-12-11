import re
from pathlib import Path


def solve(source):
    lights = bytearray(1000 * 1000)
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
                if operation == "toggle":
                    lights[index] ^= 1
                else:
                    lights[index] = operation == "turn on"
    return sum(lights)


assert solve("turn on 0,0 through 999,999") == 1_000_000
assert solve("toggle 0,0 through 999,0") == 1000
assert solve("turn on 0,0 through 999,999\nturn off 499,499 through 500,500") == 999_996
assert solve("turn on 999,999 through 999,999\ntoggle 999,999 through 999,999") == 0
assert solve("") == 0

print(f"Python: {solve(Path('../input.txt').read_text())}")
