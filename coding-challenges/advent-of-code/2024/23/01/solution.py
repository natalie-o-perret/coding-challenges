import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent))
from solver import solve

assert solve("ta-a\na-b\nb-ta", 1) == "1"
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
