from pathlib import Path


def max_joltage(bank: str, width: int) -> int:
    if (not 1 <= width <= 12 or len(bank) < width
            or any(c not in "123456789" for c in bank)):
        raise ValueError("Expected enough batteries, each rated 1 through 9")
    start, value = 0, 0
    for remaining in range(width, 0, -1):
        best = max(range(start, len(bank) - remaining + 1), key=bank.__getitem__)
        value = value * 10 + int(bank[best])
        start = best + 1
    return value


def total_joltage(source: str, width: int) -> int:
    banks = source.rstrip("\r\n").split("\n")
    return sum(max_joltage(bank.rstrip("\r"), width) for bank in banks)


assert max_joltage("123456789123", 2) == 93
assert max_joltage("9123456789123", 12) == 923456789123
assert max_joltage("111111111119", 12) == 111111111119
assert max_joltage("999999999999", 12) == 999999999999
assert total_joltage("123456789123\n9123456789123\n111111111119", 2) == 211
assert total_joltage("123456789123\n9123456789123\n111111111119", 12) == 1158024689365

print("Python:", total_joltage(Path("../input.txt").read_text(), 12))
