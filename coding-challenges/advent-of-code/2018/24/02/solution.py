import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from battle import check, minimum_winning_boost, parse


def solve(source):
    return minimum_winning_boost(parse(source))


if __name__ == "__main__":
    check()
    print(f"Python: {solve(Path('../input.txt').read_text())}")
