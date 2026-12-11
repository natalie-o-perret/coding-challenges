"""The circular reversal hash used by days 10 and 14."""


def sparse(lengths, size=256, rounds=1):
    lengths = list(lengths)
    if size < 1 or rounds < 0 or any(not 0 <= n <= size for n in lengths):
        raise ValueError("Invalid knot lengths, size or rounds")
    values = list(range(size))
    position = skip = 0
    for _ in range(rounds):
        for length in lengths:
            for i in range(length // 2):
                a, b = (position + i) % size, (position + length - 1 - i) % size
                values[a], values[b] = values[b], values[a]
            position = (position + length + skip) % size
            skip = (skip + 1) % size
    return values


def knot_hash(text):
    values = sparse([*text.encode("utf-8"), 17, 31, 73, 47, 23], rounds=64)
    output = []
    for start in range(0, 256, 16):
        value = 0
        for item in values[start : start + 16]:
            value ^= item
        output.append(value)
    return bytes(output)
