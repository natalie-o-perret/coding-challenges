import json
from functools import cmp_to_key


def compare(a, b):
    if type(a) is int and type(b) is int:
        return (a > b) - (a < b)
    a = [a] if type(a) is int else a
    b = [b] if type(b) is int else b
    assert isinstance(a, list) and isinstance(b, list)
    for x, y in zip(a, b):
        result = compare(x, y)
        if result:
            return result
    return (len(a) > len(b)) - (len(a) < len(b))


def solve(source, part):
    packets = [json.loads(line) for line in source.splitlines() if line]
    assert len(packets) % 2 == 0
    if part == 1:
        return sum(
            i // 2 + 1
            for i in range(0, len(packets), 2)
            if compare(packets[i], packets[i + 1]) < 0
        )
    a, b = [[2]], [[6]]
    packets.extend([a, b])
    packets.sort(key=cmp_to_key(compare))
    return next(i for i, p in enumerate(packets, 1) if p is a) * next(
        i for i, p in enumerate(packets, 1) if p is b
    )
