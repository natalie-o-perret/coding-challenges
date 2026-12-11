import re


def solve(source, part):
    dots, folds = set(), []
    for line in source.splitlines():
        if not line.strip():
            continue
        if match := re.fullmatch(r"(-?\d+),(-?\d+)", line.strip()):
            dots.add(tuple(map(int, match.groups())))
        elif match := re.fullmatch(r"fold along ([xy])=(-?\d+)", line.strip()):
            folds.append((match[1], int(match[2])))
        else:
            raise ValueError("invalid dot or fold")
    if not dots or not folds:
        raise ValueError("missing dots or folds")
    for axis, position in folds[:1] if part == 1 else folds:
        dots = {
            (
                2 * position - x if axis == "x" and x > position else x,
                2 * position - y if axis == "y" and y > position else y,
            )
            for x, y in dots
        }
    if part == 1:
        return len(dots)
    min_x, min_y = min(0, min(x for x, _ in dots)), min(0, min(y for _, y in dots))
    return "\n".join(
        "".join(
            "#" if (x, y) in dots else "."
            for x in range(min_x, max(x for x, _ in dots) + 1)
        )
        for y in range(min_y, max(y for _, y in dots) + 1)
    )
