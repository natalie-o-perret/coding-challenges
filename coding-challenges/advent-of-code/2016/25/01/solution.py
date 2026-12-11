import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
import assembunny


def solve(text):
    return assembunny.clock_seed(text)


assembunny.self_test()
assert solve("dec a\nout a\ninc a\nout a\njnz 1 -4") == 1
print(f"Python: {solve(Path('../input.txt').read_text())}")
