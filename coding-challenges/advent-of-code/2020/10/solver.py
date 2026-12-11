def solve(source, part):
    lines = source.strip().splitlines()
    if not lines or any(not s.isascii() or not s.isdecimal() for s in lines):
        raise ValueError("Invalid adapter")
    adapters = sorted(map(int, lines))
    if adapters[0] <= 0 or len(set(adapters)) != len(adapters):
        raise ValueError("Adapters must be distinct and positive")
    chain = [0] + adapters + [adapters[-1] + 3]
    gaps = [b - a for a, b in zip(chain, chain[1:])]
    if any(g > 3 for g in gaps):
        raise ValueError("Disconnected adapters")
    if part == 1:
        return gaps.count(1) * gaps.count(3)
    ways = {0: 1}
    for n in chain[1:]:
        ways[n] = sum(ways.get(n - d, 0) for d in (1, 2, 3))
    return ways[chain[-1]]


SAMPLE = "16\n10\n15\n5\n1\n11\n7\n19\n6\n12\n4"
assert solve(SAMPLE, 1) == 35
assert solve(SAMPLE, 2) == 8
assert solve("3", 2) == 1
