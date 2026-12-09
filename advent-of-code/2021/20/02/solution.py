import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day20 import enhance
from day20 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("." * 512 + "\n\n#\n") == 0
assert enhance("#" + "." * 511 + "\n\n.\n", 2) == 0
try:
    enhance("#" * 512 + "\n\n.\n", 2)
    assert False, "infinite lit background must be rejected"
except ValueError:
    pass
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
