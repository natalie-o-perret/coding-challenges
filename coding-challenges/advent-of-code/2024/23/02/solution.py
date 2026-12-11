import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import solve

assert solve("a-b\nb-c\nc-a\nc-d", 2) == "a,b,c"
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
