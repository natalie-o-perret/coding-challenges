import importlib.util

spec = importlib.util.spec_from_file_location("steps", "../01/solution.py")
steps = importlib.util.module_from_spec(spec)
spec.loader.exec_module(steps)
solve = steps.solve
assert solve(steps.SAMPLE, 2, 0)[1] == 15
with open("../input.txt") as file:
    print("Python:", solve(file.read(), 5, 60)[1])
