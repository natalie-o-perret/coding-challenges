from pathlib import Path
import runpy

solve = runpy.run_path("../01/solution.py")["solve"]
assert solve("Button A: X+1, Y+0\nButton B: X+0, Y+1\nPrize: X=2, Y=3", True) == 40000000000009
print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
