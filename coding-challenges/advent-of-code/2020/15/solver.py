from array import array
import re


def solve(source, turn):
    if not re.fullmatch(r"[0-9]+(?:,[0-9]+)*", source.strip()) or turn < 1:
        raise ValueError("Invalid memory game")
    start = list(map(int, source.strip().split(",")))
    if max(start) >= 1 << 31 or turn >= 1 << 31:
        raise ValueError("Memory game bounds exceeded")
    if turn <= len(start):
        return start[turn - 1]
    last = array("i", [0]) * turn
    overflow = {}
    for i, n in enumerate(start[:-1], 1):
        if n < turn:
            last[n] = i
        else:
            overflow[n] = i
    n = start[-1]
    for i in range(len(start), turn):
        if n < turn:
            previous = last[n]
            last[n] = i
        else:
            previous = overflow.get(n, 0)
            overflow[n] = i
        n = i - previous if previous else 0
    return n


assert solve("0,3,6", 2020) == 436
assert solve("1,3,2", 2020) == 1
assert solve("1,2,1", 4) == 2
assert solve("99999,0", 3) == 0
