import math


def solve(text, part):
    rows = text.splitlines()
    if (
        not rows
        or not rows[0]
        or any(len(r) != len(rows[0]) or set(r) - {".", "#"} for r in rows)
    ):
        raise ValueError("expected rectangular tree map")

    def trees(dx, dy):
        return sum(
            rows[y][(y // dy * dx) % len(rows[0])] == "#"
            for y in range(dy, len(rows), dy)
        )

    return (
        trees(3, 1)
        if part == 1
        else math.prod(trees(x, y) for x, y in [(1, 1), (3, 1), (5, 1), (7, 1), (1, 2)])
    )
