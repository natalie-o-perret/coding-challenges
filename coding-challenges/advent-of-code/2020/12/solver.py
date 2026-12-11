def solve(source, part):
    x = y = 0
    dx, dy = (1, 0) if part == 1 else (10, 1)
    lines = source.strip().splitlines()
    if not lines:
        raise ValueError("No navigation instructions")
    for line in lines:
        if (
            len(line) < 2
            or line[0] not in "NSEWLRF"
            or not line[1:].isascii()
            or not line[1:].isdecimal()
        ):
            raise ValueError("Invalid navigation instruction")
        op, n = line[0], int(line[1:])
        if op in "LR":
            if n % 90:
                raise ValueError("Rotation must be a multiple of 90")
            for _ in range((n // 90 * (1 if op == "L" else -1)) % 4):
                dx, dy = -dy, dx
        elif op == "F":
            x, y = x + n * dx, y + n * dy
        else:
            a, b = {"N": (0, n), "S": (0, -n), "E": (n, 0), "W": (-n, 0)}[op]
            if part == 1:
                x, y = x + a, y + b
            else:
                dx, dy = dx + a, dy + b
    return abs(x) + abs(y)


assert solve("F10\nN3\nF7\nR90\nF11", 1) == 25
assert solve("F10\nN3\nF7\nR90\nF11", 2) == 286
assert solve("L450\nF2", 1) == 2
