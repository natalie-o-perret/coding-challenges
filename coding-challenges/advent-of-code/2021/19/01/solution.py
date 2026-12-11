import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day19 import ROTATIONS, rotate
from day19 import solve as solve_day


def solve(source):
    return solve_day(source, 1)


assert len({rotate((1, 2, 3), rotation) for rotation in ROTATIONS}) == 24
assert solve("--- scanner 0 ---\n0,0,0\n1,2,3\n") == 2
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
