def best_square(serial, sizes):
    if serial < 0:
        raise ValueError("Serial must be nonnegative")
    sat = [[0] * 301 for _ in range(301)]
    for y in range(1, 301):
        for x in range(1, 301):
            rack = x + 10
            power = ((rack * y + serial) * rack // 100) % 10 - 5
            sat[y][x] = power + sat[y - 1][x] + sat[y][x - 1] - sat[y - 1][x - 1]
    best = -(10**9)
    answer = None
    for size in sizes:
        for y in range(size, 301):
            for x in range(size, 301):
                power = (
                    sat[y][x]
                    - sat[y - size][x]
                    - sat[y][x - size]
                    + sat[y - size][x - size]
                )
                if power > best:
                    best, answer = power, (x - size + 1, y - size + 1, size)
    return answer


def solve(source):
    x, y, _ = best_square(int(source.strip()), [3])
    return f"{x},{y}"


if __name__ == "__main__":
    assert solve("18") == "33,45"
    assert solve("42") == "21,61"
    with open("../input.txt") as source:
        print(f"Python: {solve(source.read())}")
