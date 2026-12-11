import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from core import solve

assert solve("1, 1\n1, 6\n8, 3\n3, 4\n5, 5\n8, 9", 1) == 17
assert solve("0,0", 1) == 0
print(f"Python: {solve(open('../input.txt').read(), 1)}")
