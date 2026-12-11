from pathlib import Path


def parse(text):
    text = text.strip()
    if not text or not text.isascii() or not text.isdecimal() or int(text) <= 0:
        raise ValueError("Expected one positive integer")
    return int(text)


def sieve(limit, factor, cap):
    houses = [0] * (limit + 1)
    for elf in range(1, limit + 1):
        last = min(limit, elf * cap) if cap else limit
        for house in range(elf, last + 1, elf):
            houses[house] += factor * elf
    return houses


def solve(target, factor=11, cap=50):
    if target <= 0:
        raise ValueError("Target must be positive")
    # A house's own elf alone guarantees this upper bound.
    houses = sieve((target - 1) // factor + 1, factor, cap)
    return next(house for house in range(1, len(houses)) if houses[house] >= target)


assert solve(150) == 8
for factor, cap in [(10, 0), (11, 50)]:
    houses = sieve(100, factor, cap)
    for house in range(1, 101):
        assert houses[house] == factor * sum(
            elf
            for elf in range(1, house + 1)
            if house % elf == 0 and (not cap or house // elf <= cap)
        )
    for target in [1, factor, factor + 1, 149, 150, 151, 910, 1001]:
        expected = next(h for h in range(1, 101) if houses[h] >= target)
        assert solve(target, factor, cap) == expected
assert sieve(51, 11, 50)[51] == 781
assert sieve(50, 11, 50)[50] == 1023
assert sieve(36, 10, 0)[36] == 910
for invalid in ["", "0", "-1", "+1", "1 2", "1.5"]:
    try:
        parse(invalid)
    except ValueError:
        pass
    else:
        raise AssertionError("Invalid input accepted")

print(f"Python: {solve(parse(Path('../input.txt').read_text()))}")
