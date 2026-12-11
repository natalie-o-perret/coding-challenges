import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import distress, solve

assert solve(Path("../example.txt").read_text(), 2) == 16000004000000
assert distress("Sensor at x=0, y=0: closest beacon is at x=3, y=0", 2) == 8000002
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
