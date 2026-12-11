import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import solve

assert solve("1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc", 2) == 1
print(f"Python: {solve(Path('../input.txt').read_text(), 2)}")
