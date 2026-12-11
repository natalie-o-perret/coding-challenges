import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import solve

assert solve("1,0\n1,1\n1,2", 1, 3, 2) == "4"
assert solve("0,0", 1, 3, 1) == "-1"
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
