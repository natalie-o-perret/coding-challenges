import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
from knot import knot_hash


def solve(source):
    return knot_hash(source.rstrip("\r\n")).hex()


assert solve("") == "a2582a3a0e66e6e86e3812dcb672a272"
assert solve("1,2,3\n") == "3efbe78a8d82f29979031a4aa0b16a9d"
print(f"Python: {solve(Path('../input.txt').read_text())}")
