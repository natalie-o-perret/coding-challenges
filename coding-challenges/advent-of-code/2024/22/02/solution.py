import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import solve, step

assert step(123) == 15887950
assert solve("1\n2\n3\n2024", 2) == 23
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
