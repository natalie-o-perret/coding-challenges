from math import lcm


def solve(source, part):
    layers = []
    for line in source.strip().splitlines():
        depth, size = map(int, line.split(": "))
        assert depth >= 0 and size >= 1
        layers.append((depth, 2 * (size - 1), size))
    if part == 1:
        return sum(d * r for d, p, r in layers if p == 0 or d % p == 0)
    if any(p == 0 for _, p, _ in layers):
        return -1
    period = lcm(*(p for _, p, _ in layers))
    for delay in range(period):
        if all((delay + d) % p != 0 for d, p, _ in layers):
            return delay
    return -1
