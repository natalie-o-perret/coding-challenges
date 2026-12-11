import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
from knot import sparse


def solve(source):
    lengths = [int(n) for n in source.rstrip("\r\n").split(",")]
    assert all(0 <= n <= 256 for n in lengths)
    ring = sparse(lengths)
    return ring[0] * ring[1]


assert sparse([3, 4, 1, 5], 5)[:2] == [3, 4]
assert solve("1,2,3") == 0
print(f"Python: {solve(Path('../input.txt').read_text())}")
