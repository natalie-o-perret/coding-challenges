import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import coverage, solve

assert solve(Path("../example.txt").read_text(), 1) == 11999999
assert coverage("Sensor at x=0, y=0: closest beacon is at x=2, y=0", 0) == 4
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
