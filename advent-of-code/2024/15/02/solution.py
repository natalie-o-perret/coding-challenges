from pathlib import Path
import runpy

solve = runpy.run_path("../01/solution.py")["solve"]
assert solve("#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", True) == 204
print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
