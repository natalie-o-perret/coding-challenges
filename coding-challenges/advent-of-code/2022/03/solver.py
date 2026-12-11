def solve(source, part):
    lines = source.splitlines()
    groups = (
        ([line[: len(line) // 2], line[len(line) // 2 :]] for line in lines)
        if part == 1
        else (lines[i : i + 3] for i in range(0, len(lines), 3))
    )
    total = 0
    for group in groups:
        common = set.intersection(*map(set, group))
        assert len(common) == 1
        c = common.pop()
        assert c.isascii() and c.isalpha()
        total += ord(c) - (ord("a") - 1 if c.islower() else ord("A") - 27)
    return total
