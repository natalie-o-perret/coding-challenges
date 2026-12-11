import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve, judge

assert judge(65, 8921, 5, 1, 1) == 1
assert judge(65, 8921, 1056, 4, 8) == 1
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
