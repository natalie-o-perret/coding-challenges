from math import prod
from pathlib import Path


def solve(source):
    rows = source.replace("\r\n", "\n").rstrip("\n").split("\n")
    if len(rows) < 2 or any(c not in "0123456789 " for r in rows[:-1] for c in r):
        raise ValueError("invalid worksheet")
    if any(c not in "+* " for c in rows[-1]):
        raise ValueError("invalid operators")
    numbers, ops = [r.split() for r in rows[:-1]], rows[-1].split()
    if (
        not ops
        or any(op not in ("+", "*") for op in ops)
        or any(len(r) != len(ops) for r in numbers)
    ):
        raise ValueError("ragged worksheet")
    total = 0
    for col, op in enumerate(ops):
        values = [int(r[col]) for r in numbers]
        total += sum(values) if op == "+" else prod(values)
    return total


assert solve(" 12   3\n  4  25\n +   * \n") == 91
assert solve("1 0\n2 3\n+ *\n") == 3
print(f"Python: {solve(Path('../input.txt').read_text())}")
