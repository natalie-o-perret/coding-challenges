import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import solve, step

assert step(123) == 15887950
assert solve("1\n10\n100\n2024", 1) == 37327623
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
