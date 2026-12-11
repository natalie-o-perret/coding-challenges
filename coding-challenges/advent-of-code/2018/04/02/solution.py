import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from core import solve, SAMPLE

assert solve(SAMPLE, 2) == 792
assert solve("[1518-01-01 00:00] Guard #1 begins shift", 2) == 0
print(f"Python: {solve(open('../input.txt').read(), 2)}")
