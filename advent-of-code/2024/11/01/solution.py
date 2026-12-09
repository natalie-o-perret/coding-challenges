from functools import cache
from pathlib import Path


@cache
def stones(value, steps):
    if not steps:
        return 1
    if not value:
        return stones(1, steps - 1)
    text = str(value)
    if len(text) % 2 == 0:
        half = len(text) // 2
        return stones(int(text[:half]), steps - 1) + stones(int(text[half:]), steps - 1)
    return stones(value * 2024, steps - 1)


def solve(source, steps=25):
    fields = source.split()
    if not fields or any(not f.isascii() or not f.isdigit() for f in fields):
        raise ValueError("Invalid stones")
    return sum(stones(int(f), steps) for f in fields)


assert solve("125 17") == 55312
assert solve("125 17", 75) == 65601038650482
assert solve("1000", 1) == 2
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
