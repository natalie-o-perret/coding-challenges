import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve("ne,ne,sw,sw", 1) == 0
assert solve("se,sw,se,sw,sw", 1) == 3
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
