def solve(source, part):
    x = y = peak = 0
    steps = {
        "n": (0, 1),
        "ne": (1, 0),
        "se": (1, -1),
        "s": (0, -1),
        "sw": (-1, 0),
        "nw": (-1, 1),
    }
    for step in source.strip().split(","):
        dx, dy = steps[step]
        x += dx
        y += dy
        peak = max(peak, abs(x), abs(y), abs(x + y))
    return max(abs(x), abs(y), abs(x + y)) if part == 1 else peak
