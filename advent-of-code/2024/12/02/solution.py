from pathlib import Path
import runpy

solve = runpy.run_path("../01/solution.py")["solve"]
assert solve("AAA\nABA\nAAA", True) == 68
print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
