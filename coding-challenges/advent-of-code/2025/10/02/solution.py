from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import self_test, solve

self_test()
print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
