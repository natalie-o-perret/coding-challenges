import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "common"))
import assembunny


def solve(text):
    return assembunny.run(text, initial_a=7)


assembunny.self_test()
assert solve("inc a") == 8
print(f"Python: {solve(Path('../input.txt').read_text())}")
