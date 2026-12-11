import sys

sys.path.insert(0, "..")
from solver import closest, survivors

assert (
    closest("p=<3,0,0>, v=<2,0,0>, a=<-1,0,0>\np=<4,0,0>, v=<0,0,0>, a=<-2,0,0>") == 0
)
assert (
    closest("p=<0,0,0>, v=<2,0,0>, a=<0,0,0>\np=<99999,0,0>, v=<1,0,0>, a=<0,0,0>") == 1
)
print(f"Python: {closest(open('../input.txt').read())}")
