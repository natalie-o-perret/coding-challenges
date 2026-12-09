from itertools import groupby


def valid(number, part):
    digits = str(number)
    groups = [len(list(g)) for _, g in groupby(digits)]
    return len(digits) == 6 and list(digits) == sorted(digits) and any(n >= 2 if part == 1 else n == 2 for n in groups)


def solve(text, part):
    lo, hi = map(int, text.strip().split("-"))
    if not 100000 <= lo <= hi <= 999999:
        raise ValueError("invalid six-digit range")
    return sum(valid(number, part) for number in range(lo, hi + 1))


def check():
    assert valid(111111, 1) and not valid(111111, 2)
    assert not valid(223450, 1) and not valid(123789, 1)
    assert valid(112233, 2) and valid(111122, 2) and not valid(123444, 2)
    return True
