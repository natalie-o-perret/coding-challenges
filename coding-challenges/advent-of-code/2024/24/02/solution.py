import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import parse, repair, self_test


def solve(source):
    return repair(*parse(source))


self_test()
print(f"Python: {solve(Path('../input.txt').read_text())}")
