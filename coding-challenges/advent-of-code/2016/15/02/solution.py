from pathlib import Path
import math
import re


def solve(text, extra):
    discs = []
    for line in text.strip().splitlines():
        match = re.fullmatch(
            r"Disc #(\d+) has (\d+) positions; at time=0, it is at position (\d+)\.",
            line.strip(),
        )
        if not match:
            raise ValueError("Invalid disc")
        i, size, pos = map(int, match.groups())
        assert i == len(discs) + 1 and size > 0 and 0 <= pos < size
        discs.append((size, pos))
    assert discs
    if extra:
        discs.append((11, 0))
    time, step = 0, 1
    for i, (size, pos) in enumerate(discs, 1):
        divisor = math.gcd(step, size)
        if (time + i + pos) % divisor:
            raise ValueError("No solution")
        while (time + i + pos) % size:
            time += step
        step = math.lcm(step, size)
    return time


sample = "Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1."
assert solve(sample, False) == 5
assert solve(sample, True) == 85
print("Python:", solve(Path("../input.txt").read_text(), Path.cwd().name == "02"))
