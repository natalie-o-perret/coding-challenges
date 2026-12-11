def solve(source, part):
    digits = source.strip()
    assert digits and all("0" <= c <= "9" for c in digits)
    assert part == 1 or len(digits) % 2 == 0
    step = 1 if part == 1 else len(digits) // 2
    return sum(
        int(c) for i, c in enumerate(digits) if c == digits[(i + step) % len(digits)]
    )


assert solve("1212", 1) == 0
assert solve("1111", 1) == 4
assert solve("1122", 1) == 3
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 1)}")
