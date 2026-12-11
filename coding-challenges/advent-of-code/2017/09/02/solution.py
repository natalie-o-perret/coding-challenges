import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 2) == 8
assert solve('<{o"i!a,<{i<a>', 2) == 10
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
