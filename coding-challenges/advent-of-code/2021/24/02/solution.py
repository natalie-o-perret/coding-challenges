import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
from day24 import execute, parse
from day24 import solve as solve_day


def solve(source):
    return solve_day(source, 2)


assert solve("inp z\ninp x\nmul z 3\neql z x\n") == 11
assert execute(parse("inp x\nmul x -1\ndiv x 2\n"), [3])[1] == -1
if __name__ == "__main__":
    print("Python:", solve(Path("../input.txt").read_text()))
