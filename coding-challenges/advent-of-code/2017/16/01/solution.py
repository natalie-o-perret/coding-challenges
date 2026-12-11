import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import solve, dance

assert dance("s1,x3/4,pe/b", 5, 1) == "baedc"
assert dance("s1,x3/4,pe/b", 5, 2) == "ceadb"
assert dance("s1,x3/4,pe/b", 5, 1000000000) == "abcde"
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
