import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from aoc2018_day10 import alignment, checks, parse


def solve(source):
    return alignment(parse(source))


if __name__ == "__main__":
    checks()
    print(f"Python: {solve(Path('../input.txt').read_text())}")
