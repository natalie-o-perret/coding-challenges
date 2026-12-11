def numbers(source):
    lines = source.strip().splitlines()
    if not lines or any(not x.isascii() or not x.isdecimal() for x in lines):
        raise ValueError("Expected positive integers")
    values = list(map(int, lines))
    if any(x <= 0 for x in values):
        raise ValueError("Expected positive integers")
    return values


def solve(source, part, preamble=25):
    values = numbers(source)
    if preamble < 2 or len(values) <= preamble:
        raise ValueError("Not enough numbers")
    for i in range(preamble, len(values)):
        seen = set()
        valid = False
        for n in values[i - preamble : i]:
            if values[i] - n in seen:
                valid = True
                break
            seen.add(n)
        if not valid:
            invalid = values[i]
            break
    else:
        raise ValueError("No invalid number")
    if part == 1:
        return invalid
    for start in range(len(values)):
        total = 0
        for end in range(start, len(values)):
            total += values[end]
            if total == invalid and end > start:
                span = values[start : end + 1]
                return min(span) + max(span)
            if total >= invalid:
                break
    raise ValueError("No contiguous range")


SAMPLE = "35\n20\n15\n25\n47\n40\n62\n55\n65\n95\n102\n117\n150\n182\n127\n219\n299\n277\n309\n576"
assert solve(SAMPLE, 1, 5) == 127
assert solve(SAMPLE, 2, 5) == 62
assert solve("1\n2\n3\n4\n5\n10", 1, 5) == 10
