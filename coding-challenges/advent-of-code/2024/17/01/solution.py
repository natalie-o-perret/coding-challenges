import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import run, solve

assert run([0, 1, 5, 4, 3, 0], 729, 0, 0) == [4, 6, 3, 5, 6, 3, 5, 2, 1, 0]
assert run([6, 1, 7, 2, 4, 0, 1, 3, 2, 5, 5, 5], 20, 0, 0) == [4]
assert run([3, 0], 1, 0, 0) is None
assert run([3, 3, 0, 5, 4, 3, 6, 0], 1, 0, 0) == [1]
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
