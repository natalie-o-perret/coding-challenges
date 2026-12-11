import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import solve

assert solve("029A", 25) == 2379451789590
assert solve("029A\n980A\n179A\n456A\n379A", 25) == 154115708116294
print(f"Python: {solve(Path('../input.txt').read_text(), 25)}")
