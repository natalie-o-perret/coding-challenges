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
    ids = sections[1].splitlines()
    if not all(s.isascii() and s.isdecimal() for s in ids):
        raise ValueError("invalid ingredient ID")
    return sum(any(low <= int(s) <= high for low, high in ranges) for s in ids)


assert solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n") == 3
assert solve("0-0\n\n0\n0\n1\n") == 2
print(f"Python: {solve(Path('../input.txt').read_text())}")
