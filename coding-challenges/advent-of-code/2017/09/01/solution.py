import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 1) == 9
assert solve("{{<!!>},{<!!>}}", 2) == 0
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
