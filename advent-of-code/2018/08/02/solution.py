import importlib.util

spec = importlib.util.spec_from_file_location("tree", "../01/solution.py")
tree = importlib.util.module_from_spec(spec)
spec.loader.exec_module(tree)
solve = tree.solve
assert solve(tree.SAMPLE) == (138, 66)
with open("../input.txt") as file:
    print("Python:", solve(file.read())[1])
