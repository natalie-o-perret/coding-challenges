import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import solve

assert solve("1010\n1010\n1000\n500\n520", 1) == 1020100
assert solve("1010\n1010\n1000\n500\n520", 2) == 260000000
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
