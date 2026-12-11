def solve(source, part):
    values = sorted(map(int, source.strip().split(",")))
    if part == 1:
        median = values[len(values) // 2]
        return sum(abs(value - median) for value in values)
    mean = sum(values) // len(values)
    return min(
        sum((distance := abs(value - target)) * (distance + 1) // 2 for value in values)
        for target in (mean, mean + 1)
    )
