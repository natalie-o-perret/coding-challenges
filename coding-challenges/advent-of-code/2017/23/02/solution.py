import sys

sys.path.insert(0, "../../common")
from vm import mul_count, coprocessor

assert mul_count("set h 2\nmul h 3\nsub h -1") == 1
assert coprocessor("set h 2\nmul h 3\nsub h -1") == 7
print(f"Python: {coprocessor(open('../input.txt').read())}")
