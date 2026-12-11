import re


def solve(source, part):
    result = 0
    for line in source.splitlines():
        match = re.fullmatch(r"(\d+)-(\d+),(\d+)-(\d+)", line)
        assert match
        a, b, c, d = map(int, match.groups())
        assert a <= b and c <= d
        result += (
            ((a <= c and d <= b) or (c <= a and b <= d))
            if part == 1
            else max(a, c) <= min(b, d)
        )
    return result
