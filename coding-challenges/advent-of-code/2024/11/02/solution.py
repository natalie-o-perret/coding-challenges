from pathlib import Path
import runpy

solve = runpy.run_path("../01/solution.py")["solve"]
assert solve("125 17", 75) == 65601038650482
print(f"Python: {solve(Path('../input.txt').read_text(), 75)}")
