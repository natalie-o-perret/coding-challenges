from pathlib import Path


def solve(text, recursive):
    text = "".join(text.split())

    def length(start, end):
        total, i = 0, start
        while i < end:
            if text[i] != "(":
                total += 1
                i += 1
                continue
            close = text.index(")", i, end)
            size, count = map(int, text[i + 1 : close].split("x"))
            assert size >= 0 and count >= 0 and close + 1 + size <= end
            total += count * (
                length(close + 1, close + 1 + size) if recursive else size
            )
            i = close + 1 + size
        return total

    return length(0, len(text))


assert solve("X(8x2)(3x3)ABCY", False) == 18
assert solve("X(8x2)(3x3)ABCY", True) == 20
print("Python:", solve(Path("../input.txt").read_text(), Path.cwd().name == "02"))
