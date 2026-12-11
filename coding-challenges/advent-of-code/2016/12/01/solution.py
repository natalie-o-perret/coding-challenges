import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
import assembunny

assert assembunny.solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) == 42
assert assembunny.solve("cpy c a", 1) == 1
print(
    "Python:",
    assembunny.solve(Path("../input.txt").read_text(), int(Path.cwd().name == "02")),
)
