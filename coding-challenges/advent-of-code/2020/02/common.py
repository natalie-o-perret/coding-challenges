import re


def solve(text, part):
    total = 0
    for line in text.splitlines():
        match = re.fullmatch(r"([0-9]+)-([0-9]+) ([a-z]): ([a-z]+)", line)
        if not match:
            raise ValueError("invalid password policy")
        lo, hi = map(int, match.group(1, 2))
        letter, password = match.group(3, 4)
        if not 1 <= lo <= hi or (part == 2 and hi > len(password)):
            raise ValueError("policy positions outside password")
        total += (
            lo <= password.count(letter) <= hi
            if part == 1
            else (password[lo - 1] == letter) != (password[hi - 1] == letter)
        )
    return total
