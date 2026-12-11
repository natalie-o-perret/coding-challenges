import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve, region_count

assert region_count([0, 1, 129, 258]) == 2
assert region_count([127, 128]) == 2
assert solve("flqrgnkx", 2) == 1242
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
