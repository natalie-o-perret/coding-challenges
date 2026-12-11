import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import loop_shift, quine, solve

assert loop_shift([0, 3, 5, 4, 3, 0]) == 3
assert loop_shift([1, 0, 0, 3, 5, 4, 3, 0]) == 0
assert quine([0, 3, 5, 4, 3, 0], 0, 0) == 117440
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
