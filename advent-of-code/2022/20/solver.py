def solve(source, part):
    values = [
        int(line) * (1 if part == 1 else 811589153) for line in source.splitlines()
    ]
    assert len(values) > 1 and values.count(0) == 1
    order = list(range(len(values)))
    for _ in range(1 if part == 1 else 10):
        for identity, value in enumerate(values):
            old = order.index(identity)
            order.pop(old)
            order.insert((old + value) % len(order), identity)
    zero = order.index(values.index(0))
    return sum(values[order[(zero + n) % len(order)]] for n in (1000, 2000, 3000))
