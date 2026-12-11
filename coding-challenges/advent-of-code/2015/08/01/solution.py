from pathlib import Path


def literal_overhead(literal: str) -> int:
    if len(literal) < 2 or literal[0] != '"' or literal[-1] != '"':
        raise ValueError("Expected a quoted literal")
    overhead, index = 2, 1
    while index < len(literal) - 1:
        char = literal[index]
        if char == '"' or ord(char) < 32:
            raise ValueError("Unescaped quote or control character")
        if char != "\\":
            index += 1
        elif index + 1 < len(literal) - 1 and literal[index + 1] in '\\"':
            overhead += 1
            index += 2
        elif (
            index + 3 < len(literal) - 1
            and literal[index + 1] == "x"
            and all(
                char in "0123456789abcdefABCDEF"
                for char in literal[index + 2 : index + 4]
            )
        ):
            overhead += 3
            index += 4
        else:
            raise ValueError("Invalid escape")
    return overhead


assert sum(map(literal_overhead, ['""', '"abc"', r'"aaa\"aaa"', r'"\x27"'])) == 12
assert literal_overhead(r'"\\"') == 3
assert literal_overhead('"e\u0301🙂"') == 2
for invalid in ["", '"', "abc", r'"\q"', r'"\x0"', r'"\xgg"', '"a"b"', '"\\"', '"\t"']:
    try:
        literal_overhead(invalid)
    except ValueError:
        pass
    else:
        raise AssertionError(f"Accepted malformed literal: {invalid!r}")

with Path("../input.txt").open() as source:
    answer = sum(literal_overhead(line.removesuffix("\n")) for line in source)
print(f"Python: {answer}")
