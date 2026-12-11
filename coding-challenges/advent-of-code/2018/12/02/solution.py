import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from aoc2018_day12 import checks, grow, parse


def solve(source):
    return grow(*parse(source), 50000000000)


if __name__ == "__main__":
    checks()
    print(f"Python: {solve(Path('../input.txt').read_text())}")
