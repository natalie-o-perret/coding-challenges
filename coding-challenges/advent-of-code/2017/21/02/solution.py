import sys

sys.path.insert(0, "..")
from solver import count_pixels, variants

assert count_pixels("../.# => ##./#../...\n.#./..#/### => #..#/..../..../#..#", 2) == 12
assert len(set(variants(("#..", ".##", "...")))) == 8
print(f"Python: {count_pixels(open('../input.txt').read(), 18)}")
