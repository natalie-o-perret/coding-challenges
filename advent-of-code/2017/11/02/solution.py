import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve("ne,ne,sw,sw", 2) == 2
assert solve("ne,ne,ne", 2) == 3
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
