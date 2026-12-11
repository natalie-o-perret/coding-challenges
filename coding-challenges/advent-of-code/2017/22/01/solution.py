import sys

sys.path.insert(0, "..")
from solver import infect

assert infect("..#\n#..\n...", 7, False) == 5
assert infect("..#\n#..\n...", 70, False) == 41
assert infect("..#\n#..\n...", 100, True) == 26
print(f"Python: {infect(open('../input.txt').read(), 10_000, False)}")
