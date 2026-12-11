def solve(source, part):
    source = source.strip()
    n = 4 if part == 1 else 14
    return next(
        i for i in range(n, len(source) + 1) if len(set(source[i - n : i])) == n
    )
