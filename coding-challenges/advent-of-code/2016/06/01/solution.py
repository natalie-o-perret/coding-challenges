from pathlib import Path
import re


def solve(source, part):
    rows = source.strip().splitlines()
    if (
        not rows
        or not rows[0]
        or any(
            len(row) != len(rows[0])
            or not row.isascii()
            or not row.islower()
            or not row.isalpha()
            for row in rows
        )
    ):
        raise ValueError("invalid message")
    return "".join(
        sorted(set(col), key=lambda c: ((-1 if part == 1 else 1) * col.count(c), c))[0]
        for col in zip(*rows)
    )


assert (
    solve(
        "eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar",
        1,
    )
    == "easter"
)
print("Python: " + solve(Path("../input.txt").read_text(), 1))
