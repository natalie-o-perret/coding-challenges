import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from jigsaw import check, solve


def corner_product(source):
    return solve(source, 1)


check()
print(f"Python: {corner_product(Path('../input.txt').read_text())}")
