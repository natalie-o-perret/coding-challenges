from pathlib import Path
import runpy

solve = runpy.run_path("../01/solution.py")["solve"]
assert solve("p=0,0 v=1,0\np=15,0 v=-1,0", True) == 7
print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
