import sys

sys.path.insert(0, "..")
from solver import roots, survivors

assert roots(1, -3, 2) == {1, 2}
assert roots(1, 0, -2) == set()
assert (
    survivors("p=<0,0,0>, v=<1,0,0>, a=<0,0,0>\np=<4000,0,0>, v=<-1,0,0>, a=<0,0,0>")
    == 0
)
assert (
    survivors("p=<0,0,0>, v=<0,0,0>, a=<0,0,0>\np=<0,0,0>, v=<0,0,0>, a=<0,0,0>") == 0
)
print(f"Python: {survivors(open('../input.txt').read())}")
