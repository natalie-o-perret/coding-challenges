from pathlib import Path
import re
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
from md5 import hex_md5


def password(door, part, zeros=5, size=8):
    result = [""] * size
    index = filled = 0
    while filled < size:
        digest = hex_md5(door + str(index))
        index += 1
        if not digest.startswith("0" * zeros):
            continue
        if part == 1:
            result[filled] = digest[zeros]
            filled += 1
        elif digest[zeros] in "0123456789":
            position = int(digest[zeros])
            if position < size and not result[position]:
                result[position] = digest[zeros + 1]
                filled += 1
    return "".join(result)


def solve(source, part):
    door = source.strip()
    if not door or any(c.isspace() for c in door):
        raise ValueError("invalid door id")
    return password(door, part)


assert password("abc", 2, 1, 2) == "30"
print("Python: " + solve(Path("../input.txt").read_text(), 2))
