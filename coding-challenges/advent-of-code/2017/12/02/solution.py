import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve("0 <-> 2\n1 <-> 1\n2 <-> 0", 2) == 2
assert solve("0 <-> 0", 2) == 1
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
