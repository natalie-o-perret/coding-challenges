import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day22 import solve as solve_day


def solve(source):
    return solve_day(source, 1)


assert (
    solve(
        "on x=-51..-49,y=0..0,z=0..0\non x=50..51,y=0..0,z=0..0\noff x=-50..-50,y=0..0,z=0..0\n"
    )
    == 2
)
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
