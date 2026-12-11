from pathlib import Path
import re


def supports(line, part):
    if not re.fullmatch(r"[a-z]+(?:\[[a-z]+\][a-z]+)*", line):
        raise ValueError("invalid address")
    chunks = re.split(r"[\[\]]", line)
    outside, inside = chunks[::2], chunks[1::2]

    def abba(s):
        return any(
            a == d and b == c and a != b for a, b, c, d in zip(s, s[1:], s[2:], s[3:])
        )

    if part == 1:
        return any(map(abba, outside)) and not any(map(abba, inside))
    return any(
        b + a + b in inner
        for outer in outside
        for a, b, c in zip(outer, outer[1:], outer[2:])
        if a == c and a != b
        for inner in inside
    )


def solve(source, part):
    return str(sum(supports(line, part) for line in source.strip().splitlines()))


assert (
    solve(
        "abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb",
        1,
    )
    == "2"
)
print("Python: " + solve(Path("../input.txt").read_text(), 1))
