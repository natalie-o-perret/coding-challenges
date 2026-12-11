import re
from pathlib import Path


def parse(text):
    pair = re.fullmatch(r"\s*([0-9]+)\s+([0-9]+)\s*", text)
    if pair:
        row, column = map(int, pair.groups())
    else:
        labels = re.findall(r"\b(?:row|column)\b", text.lower())
        matches = re.findall(r"\b(row|column)\s+([0-9]+)\b", text.lower())
        if sorted(labels) != ["column", "row"] or len(matches) != 2:
            raise ValueError("Expected one row and one column, or two integers")
        values = {label: int(value) for label, value in matches}
        row, column = values["row"], values["column"]
    if row <= 0 or column <= 0:
        raise ValueError("Row and column must be positive")
    return row, column


def code(row, column):
    if row <= 0 or column <= 0:
        raise ValueError("Row and column must be positive")
    diagonal = row + column - 2
    index = diagonal * (diagonal + 1) // 2 + column - 1
    return 20151125 * pow(252533, index, 33554393) % 33554393


assert code(1, 1) == 20151125
assert code(2, 1) == 31916031
assert code(1, 2) == 18749137
assert code(6, 6) == 27995004
assert parse("row 6, column 6") == (6, 6)
assert parse(" 2\n1 ") == (2, 1)
assert parse("Ignore 17: column 2, row 1.") == (1, 2)
for invalid in (
    "",
    "0 1",
    "-1 2",
    "1 2 3",
    "row 1",
    "row -1, column 2",
    "row 1, column 0",
    "row 1, row 2, column 3",
    "row 1x, column 2",
):
    try:
        parse(invalid)
    except ValueError:
        pass
    else:
        raise AssertionError("Expected invalid coordinates to fail")
for row, column in ((0, 1), (1, 0), (-1, 2)):
    try:
        code(row, column)
    except ValueError:
        pass
    else:
        raise AssertionError("Expected invalid coordinates to fail")

print(f"Python: {code(*parse(Path('../input.txt').read_text()))}")
