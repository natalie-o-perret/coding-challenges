import re


def solve(source):
    tokens = source.split()
    if any(re.fullmatch(r"[+-]?[0-9]+", token) is None for token in tokens):
        raise ValueError("invalid frequency")
    values = list(map(int, tokens))
    if not values:
        raise ValueError("empty frequency list")
    return sum(values)


if __name__ == "__main__":
    assert solve("+1\n-2\n+3\n+1") == 3
    assert solve("-4\n+4") == 0
    print(f"Python: {solve(open('../input.txt').read())}")
