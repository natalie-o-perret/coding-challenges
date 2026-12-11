import re


def solve(source):
    tokens = source.split()
    if any(re.fullmatch(r"[+-]?[0-9]+", token) is None for token in tokens):
        raise ValueError("invalid frequency")
    values = list(map(int, tokens))
    if not values:
        raise ValueError("empty frequency list")
    prefixes, total = [], 0
    for value in values:
        prefixes.append(total)
        total += value
    if total == 0:
        seen = {0}
        frequency = 0
        for value in values:
            frequency += value
            if frequency in seen:
                return frequency
            seen.add(frequency)
    direction = 1 if total > 0 else -1
    step = abs(total)
    # Only neighbouring prefix levels in a residue can give the earliest repeat.
    rows = sorted(
        (p * direction % step, p * direction, i) for i, p in enumerate(prefixes)
    )
    best = None
    previous = None
    for residue, value, index in rows:
        if previous is not None and previous[0] == residue:
            _, old, first = previous
            time = (
                index if value == old else (value - old) // step * len(values) + first
            )
            if best is None or time < best[0]:
                best = time, value * direction
            if value == old:
                continue
        previous = residue, value, index
    if best is None:
        raise ValueError("frequency never repeats")
    return best[1]


if __name__ == "__main__":
    assert solve("+1\n-2\n+3\n+1") == 2
    assert solve("+3\n+3\n+4\n-2\n-4") == 10
    assert solve("-3\n-3\n-4\n+2\n+4") == -10
    assert solve("+1\n-1") == 0
    assert solve("+1000000000\n-999999999") == 1000000000
    assert solve("-1000000000\n+999999999") == -1000000000
    try:
        solve("+1")
    except ValueError:
        pass
    else:
        raise AssertionError("expected no repeat")
    print(f"Python: {solve(open('../input.txt').read())}")
