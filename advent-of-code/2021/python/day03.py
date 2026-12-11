def solve(source, part):
    rows = source.split()
    if not rows or any(
        len(row) != len(rows[0]) or set(row) - {"0", "1"} for row in rows
    ):
        raise ValueError("expected a rectangular binary report")
    width = len(rows[0])
    if part == 1:
        gamma = int(
            "".join(
                "1" if sum(row[i] == "1" for row in rows) * 2 >= len(rows) else "0"
                for i in range(width)
            ),
            2,
        )
        return gamma * (gamma ^ ((1 << width) - 1))

    def rating(most):
        candidates = rows[:]
        for i in range(width):
            if len(set(candidates)) == 1:
                break
            ones = sum(row[i] == "1" for row in candidates)
            zeros = len(candidates) - ones
            if not zeros:
                bit = "1"
            elif not ones:
                bit = "0"
            else:
                bit = "1" if (ones >= zeros if most else ones < zeros) else "0"
            candidates = [row for row in candidates if row[i] == bit]
        return int(candidates[0], 2)

    return rating(True) * rating(False)
