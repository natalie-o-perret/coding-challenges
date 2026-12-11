def step(n):
    n = (n ^ (n << 6)) & 16777215
    n = (n ^ (n >> 5)) & 16777215
    return (n ^ (n << 11)) & 16777215


def solve(text, part):
    total, prices = 0, {}
    for seed in map(int, text.split()):
        assert seed >= 0
        n, previous, changes, seen = seed, seed % 10, [], set()
        for _ in range(2000):
            n = step(n)
            price = n % 10
            changes.append(price - previous)
            previous = price
            if len(changes) >= 4:
                key = tuple(changes[-4:])
                if key not in seen:
                    prices[key] = prices.get(key, 0) + price
                    seen.add(key)
        total += n
    return total if part == 1 else max(prices.values(), default=0)
