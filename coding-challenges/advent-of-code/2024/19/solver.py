def solve(text, part):
    towels, designs = text.strip().split("\n\n")
    towels = towels.split(", ")
    assert all(towels) and len(set(towels)) == len(towels)
    counts = []
    for design in designs.splitlines():
        dp = [1] + [0] * len(design)
        for i in range(1, len(dp)):
            dp[i] = sum(
                dp[i - len(t)]
                for t in towels
                if i >= len(t) and design[i - len(t) : i] == t
            )
        counts.append(dp[-1])
    return sum(c > 0 for c in counts) if part == 1 else sum(counts)
