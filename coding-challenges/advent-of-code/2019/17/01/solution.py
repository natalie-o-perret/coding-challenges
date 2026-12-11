import sys
from pathlib import Path

sys.path.insert(0, "..")
from solver import self_test, solve

self_test()
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
