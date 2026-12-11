import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve(Path("../example.txt").read_text(), 1) == 0
assert solve("noop\n" * 20, 1) == 20
assert solve("noop\n" * 300, 1) == 720
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
