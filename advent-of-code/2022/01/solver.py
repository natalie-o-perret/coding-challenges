def solve(source, part):
    totals = sorted(
        sum(map(int, group.split())) for group in source.strip().split("\n\n")
    )
    return sum(totals[-(1 if part == 1 else 3) :])
