import sys
from pathlib import Path

sys.path.insert(0, "..")
from solver import answer, checks

checks()
print(f"Python: {answer(Path('../input.txt').read_text(), False)}")
