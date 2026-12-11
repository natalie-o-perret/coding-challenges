from pathlib import Path


def solve(source):
    sections = source.replace("\r\n", "\n").strip().split("\n\n")
    if len(sections) != 2:
        raise ValueError("expected ranges and ingredient IDs")
    ranges = []
    for line in sections[0].splitlines():
        pieces = line.split("-")
        if len(pieces) != 2 or not all(p.isascii() and p.isdecimal() for p in pieces):
            raise ValueError("invalid range")
        low, high = map(int, pieces)
        if low > high:
            raise ValueError("reversed range")
        ranges.append((low, high))
    if not all(s.isascii() and s.isdecimal() for s in sections[1].splitlines()):
        raise ValueError("invalid ingredient ID")
    total, end = 0, -1
    for low, high in sorted(ranges):
        total += max(0, high - max(low, end + 1) + 1)
        end = max(end, high)
    return total


assert solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n") == 6
assert solve("0-0\n1-1\n0-1\n\n9\n") == 2
print(f"Python: {solve(Path('../input.txt').read_text())}")
