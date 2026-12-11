import re
from pathlib import Path


def password(source: str, clicks: bool) -> int:
    position, total = 50, 0
    for line in source.rstrip("\r\n").splitlines():
        match = re.fullmatch(r"([LR])([0-9]+)", line)
        if not match or int(match[2]) > 2**63 - 1:
            raise ValueError("Expected L/R and a nonnegative signed-64-bit distance")
        direction, distance = match[1], int(match[2])
        turns, remainder = divmod(distance, 100)
        extra = (position + remainder >= 100 if direction == "R"
                 else position > 0 and remainder >= position)
        crossings = turns + extra
        movement = remainder if direction == "R" else -remainder
        position = (position + movement) % 100
        total += crossings if clicks else position == 0
    return total


assert password("L50\nL100\nR200\nL0\nR1\nL101\nR1000", False) == 6
assert password("L50\nL100\nR200\nL0\nR1\nL101\nR1000", True) == 16
assert password("L50\nL0\nR0\nL1\nR1", True) == 2
assert password("R1050", True) == password("L1050", True) == 11
assert password("", True) == 0

print("Python:", password(Path("../input.txt").read_text(), False))
