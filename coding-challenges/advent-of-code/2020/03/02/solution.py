import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import solve

assert solve("#..\n###\n###\n###\n###", 2) == 512
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
