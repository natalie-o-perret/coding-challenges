import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import geodes, solve

assert solve(Path("../example.txt").read_text(), 1) == 276
assert geodes([(1, 0, 0), (1, 0, 0), (1, 1, 0), (1, 0, 1)], 7) == 1
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
