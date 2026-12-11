from pathlib import Path


def rotate(s, n):
    n %= len(s)
    return s[-n:] + s[:-n] if n else s


def apply(s, line, inverse=False):
    t = line.split()

    def index(text):
        i = int(text)
        if not 0 <= i < len(s):
            raise ValueError("Index out of bounds")
        return i

    match t:
        case ["swap", "position", a, "with", "position", b]:
            a, b = index(a), index(b)
            chars = list(s)
            chars[a], chars[b] = chars[b], chars[a]
            return "".join(chars)
        case ["swap", "letter", a, "with", "letter", b]:
            if len(a) != 1 or len(b) != 1 or a not in s or b not in s:
                raise ValueError("Unknown letter")
            return "".join(b if c == a else a if c == b else c for c in s)
        case ["rotate", direction, count, unit] if direction in (
            "left",
            "right",
        ) and unit in ("step", "steps"):
            count = int(count)
            if count < 0:
                raise ValueError("Negative rotation")
            return rotate(
                s, count * (-1 if direction == "left" else 1) * (-1 if inverse else 1)
            )
        case ["rotate", "based", "on", "position", "of", "letter", c]:
            if len(c) != 1 or c not in s:
                raise ValueError("Unknown letter")
            if inverse:
                candidates = {
                    rotate(s, i)
                    for i in range(len(s))
                    if apply(rotate(s, i), line) == s
                }
                if len(candidates) != 1:
                    raise ValueError("Ambiguous or impossible rotate inversion")
                return candidates.pop()
            i = s.index(c)
            return rotate(s, 1 + i + (i >= 4))
        case ["reverse", "positions", a, "through", b]:
            a, b = index(a), index(b)
            if a > b:
                raise ValueError("Reversed bounds")
            return s[:a] + s[a : b + 1][::-1] + s[b + 1 :]
        case ["move", "position", a, "to", "position", b]:
            a, b = index(a), index(b)
            if inverse:
                a, b = b, a
            chars = list(s)
            chars.insert(b, chars.pop(a))
            return "".join(chars)
        case _:
            raise ValueError("Invalid instruction: " + line)


def solve(source, password, inverse=False):
    if not password or len(set(password)) != len(password):
        raise ValueError("Password requires distinct letters")
    lines = [line.strip() for line in source.splitlines() if line.strip()]
    for line in reversed(lines) if inverse else lines:
        password = apply(password, line, inverse)
    return password


assert (
    solve("swap position 0 with position 7\nmove position 1 to position 6", "abcdefgh")
    == "hcdefgba"
)
OP = "rotate based on position of letter d"
assert solve(OP, solve(OP, "abcdefgh"), True) == "abcdefgh"
try:
    solve("rotate based on position of letter a", "abcde", True)
except ValueError:
    pass
else:
    raise AssertionError("Expected ambiguous inversion")
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text(), 'fbgdceah', True)}")
