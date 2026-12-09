from itertools import combinations


def solve(text, part):
    lines = text.splitlines()
    if not lines or any(not s.isascii() or not s.isdecimal() for s in lines):
        raise ValueError("expected non-negative expense integers")
    numbers = list(map(int, lines))
    for entries in combinations(numbers, part + 1):
        if sum(entries) == 2020:
            product = 1
            for n in entries:
                product *= n
            return product
    raise ValueError("no expense combination")
