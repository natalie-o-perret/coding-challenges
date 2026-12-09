import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve, tower

assert solve(Path("../example.txt").read_text(), 1) == 3068
assert tower("<", 1000) == 2200
assert tower(">", 1000) == 2600
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
