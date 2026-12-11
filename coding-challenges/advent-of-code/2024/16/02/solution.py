from pathlib import Path
import runpy

solve = runpy.run_path("../01/solution.py")["solve"]
assert solve("#######\n#.....#\n#S#.#E#\n#.....#\n#######", True) == 12
print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
