from pathlib import Path


def encoding_overhead(literal: str) -> int:
    return 2 + literal.count('"') + literal.count("\\")


assert sum(map(encoding_overhead, ['""', '"abc"', r'"aaa\"aaa"', r'"\x27"'])) == 19
assert encoding_overhead(r'"\\"') == 6
assert encoding_overhead('"e\u0301🙂"') == 4
assert encoding_overhead("") == 2

with Path("../input.txt").open() as source:
    answer = sum(encoding_overhead(line.removesuffix("\n")) for line in source)
print(f"Python: {answer}")
