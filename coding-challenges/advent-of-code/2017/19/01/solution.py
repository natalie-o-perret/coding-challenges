import sys

sys.path.insert(0, "..")
from solver import trace

assert trace(" |\n A\n") == ("A", 2)
print(f"Python: {trace(open('../input.txt').read())[0]}")
