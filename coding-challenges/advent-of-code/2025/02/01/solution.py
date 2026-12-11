import re
from pathlib import Path


def mobius(number: int) -> int:
    sign, prime = 1, 2
    while prime * prime <= number:
        if number % prime == 0:
            number //= prime
            sign = -sign
            if number % prime == 0:
                return 0
        prime += 1
    return -sign if number > 1 else sign


def invalid_sum(source: str, any_repeats: bool) -> int:
    # shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
    ranges = []
    for item in source.strip().split(","):
        if not re.fullmatch(r"[1-9][0-9]{0,17}-[1-9][0-9]{0,17}", item.strip()):
            raise ValueError("Expected positive ranges of at most 18 digits, without leading zeroes")
        low, high = map(int, item.split("-"))
        if low > high:
            raise ValueError("Reversed range")
        ranges.append((low, high))
    merged = []
    for low, high in sorted(ranges):
        if merged and low <= merged[-1][1] + 1:
            merged[-1] = (merged[-1][0], max(high, merged[-1][1]))
        else:
            merged.append((low, high))
    total = 0
    for low, high in merged:
        for length in range(2, 19):
            for width in range(1, length // 2 + 1):
                if length % width or (not any_repeats and length != 2 * width):
                    continue
                # Mobius coefficients count IDs with several repeating periods only once.
                coefficient = -mobius(length // width) if any_repeats else 1
                factor = (10**length - 1) // (10**width - 1)
                first = max(10 ** (width - 1), (low + factor - 1) // factor)
                last = min(10**width - 1, high // factor)
                if first <= last:
                    total += coefficient * factor * (first + last) * (last - first + 1) // 2
    return total


assert invalid_sum("1-120", False) == 495
assert invalid_sum("1-120", True) == 606
assert invalid_sum("11-22,22-33", True) == 66
assert invalid_sum("121212-121212", False) == 0
assert invalid_sum("121212-121212", True) == 121212
assert invalid_sum("111111-111111", True) == 111111
assert invalid_sum("10000-10005", True) == 0
assert invalid_sum("999999999999999999-999999999999999999", True) == 999999999999999999

print("Python:", invalid_sum(Path("../input.txt").read_text(), False))
