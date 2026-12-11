import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve("0: 3\n1: 2\n4: 4\n6: 4", 2) == 10
assert solve("1: 1", 2) == -1
assert solve("0: 2\n1: 2", 2) == -1
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
