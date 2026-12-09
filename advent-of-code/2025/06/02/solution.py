from math import prod
from pathlib import Path


def solve(source):
    rows = source.replace("\r\n", "\n").rstrip("\n").split("\n")
    if len(rows) < 2 or any(c not in "0123456789 " for r in rows[:-1] for c in r):
        raise ValueError("invalid worksheet")
    if any(c not in "+* " for c in rows[-1]):
        raise ValueError("invalid operators")
    width = max(map(len, rows))
    rows = [r.ljust(width) for r in rows]
    total, values, ops = 0, [], ""
    for col in range(width + 1):
        if col == width or all(r[col] == " " for r in rows):
            if values or ops:
                if not values or len(ops) != 1:
                    raise ValueError("expected one operator per problem")
                total += sum(values) if ops == "+" else prod(values)
                values, ops = [], ""
        else:
            digits = "".join(r[col] for r in rows[:-1] if r[col] != " ")
            if digits:
                values.append(int(digits))
            ops += rows[-1][col].strip()
    if total == 0 and not any(c.isdigit() for r in rows[:-1] for c in r):
        raise ValueError("empty worksheet")
    return total


assert solve(" 12   3\n  4  25\n +   * \n") == 95
assert solve("1 0\n2 3\n+ *\n") == 15
print(f"Python: {solve(Path('../input.txt').read_text())}")
