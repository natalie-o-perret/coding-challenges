def solve(source, part):
    values = [int(line) for line in source.splitlines() if line.strip()]
    gap = 1 if part == 1 else 3
    return sum(b > a for a, b in zip(values, values[gap:]))
