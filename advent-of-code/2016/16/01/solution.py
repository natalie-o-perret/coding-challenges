from pathlib import Path


def solve(text, size):
    seed = text.strip()
    assert seed and set(seed) <= {"0", "1"} and size > 0
    lengths = [len(seed)]
    while lengths[-1] < size:
        lengths.append(2 * lengths[-1] + 1)

    def parity(level, count):
        if level == 0:
            return seed[:count].count("1") % 2
        n = lengths[level - 1]
        if count <= n:
            return parity(level - 1, count)
        rest = count - n - 1
        return parity(level - 1, n - rest) ^ (rest % 2)

    block = size & -size
    return "".join(
        str(
            parity(len(lengths) - 1, i)
            ^ parity(len(lengths) - 1, i + block)
            ^ int(block > 1)
        )
        for i in range(0, size, block)
    )


assert solve("10000", 20) == "01100"
assert solve("1", 3) == "100"
print(
    "Python:",
    solve(
        Path("../input.txt").read_text(), 35651584 if Path.cwd().name == "02" else 272
    ),
)
