from functools import cache


def pattern(text):
    rows = tuple(text.split("/"))
    if len(rows) not in (2, 3, 4) or any(
        len(row) != len(rows) or set(row) - {".", "#"} for row in rows
    ):
        raise ValueError("Invalid pattern")
    return rows


def variants(rows):
    for _ in range(4):
        yield rows
        yield tuple(row[::-1] for row in rows)
        rows = tuple("".join(row[i] for row in rows[::-1]) for i in range(len(rows)))


def count_pixels(source, iterations):
    if iterations < 0:
        raise ValueError("Negative iterations")
    rules = {}
    for line in source.splitlines():
        left, right = map(pattern, line.split(" => "))
        if len(left) not in (2, 3) or len(right) != len(left) + 1:
            raise ValueError("Invalid rule size")
        for variant in variants(left):
            if variant in rules and rules[variant] != right:
                raise ValueError("Conflicting symmetric rules")
            rules[variant] = right

    def enhance(rows):
        size = len(rows)
        block = 2 if size % 2 == 0 else 3
        output = [""] * (size // block * (block + 1))
        for y in range(0, size, block):
            for x in range(0, size, block):
                key = tuple(row[x : x + block] for row in rows[y : y + block])
                if key not in rules:
                    raise ValueError("Missing rule")
                for dy, row in enumerate(rules[key]):
                    output[y // block * (block + 1) + dy] += row
        return tuple(output)

    @cache
    def visit(rows, remaining):
        for _ in range(min(remaining, 3)):
            rows = enhance(rows)
        if remaining <= 3:
            return sum(row.count("#") for row in rows)
        return sum(
            visit(tuple(row[x : x + 3] for row in rows[y : y + 3]), remaining - 3)
            for y in range(0, 9, 3)
            for x in range(0, 9, 3)
        )

    return visit((".#.", "..#", "###"), iterations)
