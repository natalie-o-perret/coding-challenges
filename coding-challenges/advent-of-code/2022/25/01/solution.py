import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve(Path("../example.txt").read_text(), 1) == "2=-1=0"
assert solve("=\n", 1) == "="
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
