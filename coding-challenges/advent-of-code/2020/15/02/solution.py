import sys
from pathlib import Path

sys.path.insert(0, "..")
from solver import solve

print(f"Python: {solve(Path('../input.txt').read_text(), 30000000)}")
