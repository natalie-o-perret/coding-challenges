def solve(source, part):
    banks = [int(x) for x in source.split()]
    assert banks and min(banks) >= 0
    seen = {}
    steps = 0
    while tuple(banks) not in seen:
        seen[tuple(banks)] = steps
        index = banks.index(max(banks))
        blocks = banks[index]
        banks[index] = 0
        whole, extra = divmod(blocks, len(banks))
        banks = [value + whole for value in banks]
        for k in range(1, extra + 1):
            banks[(index + k) % len(banks)] += 1
        steps += 1
    return steps if part == 1 else steps - seen[tuple(banks)]


assert solve("0", 1) == 1
assert solve("1 1", 1) == 2
assert solve("0 2 7 0", 1) == 5
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 1)}")
