import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day16 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("D2FE28") == 2021
assert solve("38006F45291200") == 1
try:
    solve("D2FE29")
    assert False, "nonzero trailing bits must be rejected"
except ValueError:
    pass
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
