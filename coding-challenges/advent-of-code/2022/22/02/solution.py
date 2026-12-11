import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve

assert solve(Path("../example.txt").read_text(), 2) == 5031
assert (
    solve("   ..\n   ..\n ......\n ......\n   ..\n   ..\n   ..\n   ..\n\n8R8L\n", 2)
    == 1016
)
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
