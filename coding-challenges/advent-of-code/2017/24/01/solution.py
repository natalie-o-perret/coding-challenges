import sys

sys.path.insert(0, "..")
from solver import bridges

assert bridges("0/1\n0/1\n1/1") == (4, 4)
assert bridges("0/5\n0/1\n1/1\n1/1") == (5, 5)
print(f"Python: {bridges(open('../input.txt').read())[0]}")
