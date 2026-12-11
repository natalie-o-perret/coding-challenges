from pathlib import Path


def solve(source, maximum=4294967295):
    ranges = []
    for line in source.splitlines():
        if not line.strip():
            continue
        a, b = map(int, line.split("-"))
        if not 0 <= a <= b <= maximum:
            raise ValueError("Invalid inclusive range")
        ranges.append((a, b))
    cursor, count, first = 0, 0, None
    for a, b in sorted(ranges) + [(maximum + 1, maximum + 1)]:
        if a > cursor:
            if first is None:
                first = cursor
            count += a - cursor
        cursor = max(cursor, b + 1)
    return first, count


assert solve("5-8\n0-2\n4-7", 9) == (3, 2)
assert solve("0-4294967295") == (None, 0)
assert solve("") == (0, 4294967296)
if __name__ == "__main__":
    first, _ = solve(Path("../input.txt").read_text())
    if first is None:
        raise ValueError("No allowed address")
    print(f"Python: {first}")
