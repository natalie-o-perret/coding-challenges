from pathlib import Path


def solve(source):
    locks, keys = [], []
    for block in source.replace("\r", "").strip().split("\n\n"):
        rows = block.splitlines()
        assert len(rows) == 7 and all(
            len(r) == 5 and set(r) <= {"#", "."} for r in rows
        )
        lock = rows[0] == "#####" and rows[-1] == "....."
        key = rows[0] == "....." and rows[-1] == "#####"
        assert lock or key
        columns = list(zip(*rows))
        for column in columns:
            ordered = column if lock else column[::-1]
            assert "#" not in "".join(ordered).lstrip("#")
        (locks if lock else keys).append([column.count("#") - 1 for column in columns])
    return sum(
        all(a + b <= 5 for a, b in zip(lock, key)) for lock in locks for key in keys
    )


assert (
    solve(
        "#####\n.....\n.....\n.....\n.....\n.....\n.....\n\n.....\n.....\n.....\n.....\n.....\n.....\n#####"
    )
    == 1
)
assert (
    solve(
        "#####\n#####\n#####\n#####\n#####\n#####\n.....\n\n.....\n.....\n.....\n.....\n.....\n#####\n#####"
    )
    == 0
)
print(f"Python: {solve(Path('../input.txt').read_text())}")
