import sys
from pathlib import Path

sys.path.insert(0, "..")
from solver import check, solve

check()
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
