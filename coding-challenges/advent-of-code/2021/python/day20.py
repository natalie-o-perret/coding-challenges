import re


def enhance(source, steps):
    groups = re.split(r"\n\s*\n", source.strip())
    if len(groups) != 2:
        raise ValueError("expected algorithm and image")
    algorithm = "".join(groups[0].split())
    rows = groups[1].split()
    if (
        len(algorithm) != 512
        or set(algorithm) - {".", "#"}
        or not rows
        or any(len(row) != len(rows[0]) or set(row) - {".", "#"} for row in rows)
    ):
        raise ValueError("invalid enhancement input")
    exceptions = {
        (x, y)
        for y, row in enumerate(rows)
        for x, pixel in enumerate(row)
        if pixel == "#"
    }
    background = False
    for _ in range(steps):
        following = set()
        next_background = algorithm[511 if background else 0] == "#"
        if exceptions:
            min_x, max_x = (
                min(x for x, _ in exceptions) - 1,
                max(x for x, _ in exceptions) + 1,
            )
            min_y, max_y = (
                min(y for _, y in exceptions) - 1,
                max(y for _, y in exceptions) + 1,
            )
            for y in range(min_y, max_y + 1):
                for x in range(min_x, max_x + 1):
                    index = 0
                    for b in range(y - 1, y + 2):
                        for a in range(x - 1, x + 2):
                            index = index * 2 + (background ^ ((a, b) in exceptions))
                    if (algorithm[index] == "#") != next_background:
                        following.add((x, y))
        exceptions, background = following, next_background
    if background:
        raise ValueError("infinitely many lit pixels")
    return len(exceptions)


def solve(source, part):
    return enhance(source, 2 if part == 1 else 50)
