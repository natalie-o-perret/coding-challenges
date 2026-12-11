import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from combat import check, solve as combat_solve


def solve(source):
    return combat_solve(source, True)


if __name__ == "__main__":
    check()
    print(f"Python: {solve(Path('../input.txt').read_text())}")
