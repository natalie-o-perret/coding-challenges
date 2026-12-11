import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve, tower

assert solve(Path("../example.txt").read_text(), 2) == 1514285714288
assert tower("<", 1000000000000) == 2200000000000
assert tower(">", 1000000000000) == 2600000000000
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
