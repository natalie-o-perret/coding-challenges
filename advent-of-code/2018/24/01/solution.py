import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from battle import check, fight, parse


def solve(source):
    winner, units = fight(parse(source))
    if winner < 0:
        raise ValueError("Stalemate has no winning army")
    return units


if __name__ == "__main__":
    check()
    print(f"Python: {solve(Path('../input.txt').read_text())}")
