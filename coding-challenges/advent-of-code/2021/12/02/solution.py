import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day12 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("start-a\na-end\n") == 1
assert solve("start-A\nA-B\nstart-end\n") == 1
try:
    solve("start-A\nA-B\nB-end\n")
    assert False, "big-cave cycle must be rejected"
except ValueError:
    pass
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
