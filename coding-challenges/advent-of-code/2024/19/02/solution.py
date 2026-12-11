import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import solve

assert solve("a, aa\n\naaa\nb", 2) == 3
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
