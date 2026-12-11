from pathlib import Path


def solve(source, rows):
    text = source.strip()
    if not text or set(text) - set(".^") or rows < 0:
        raise ValueError("Invalid row or row count")
    row = sum((c == "^") << i for i, c in enumerate(text))
    mask = (1 << len(text)) - 1
    safe = 0
    for _ in range(rows):
        safe += len(text) - row.bit_count()
        row = ((row << 1) ^ (row >> 1)) & mask
    return safe


assert solve(".^^.^.^^^^", 10) == 38
assert solve("^", 2) == 1
assert solve("^" + "." * 63 + "^", 2) == 126
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text(), 400000)}")
