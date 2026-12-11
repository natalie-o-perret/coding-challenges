import re
from collections import deque
from math import lcm


def business(source, rounds, relief):
    monkeys = []
    for block in source.strip().split("\n\n"):
        lines = [line.strip() for line in block.splitlines()]
        assert len(lines) == 6 and lines[0] == f"Monkey {len(monkeys)}:"
        items = deque(map(int, re.findall(r"\d+", lines[1])))
        match = re.fullmatch(r"Operation: new = old ([+*]) (old|\d+)", lines[2])
        assert match
        divisor, yes, no = [int(re.findall(r"\d+", line)[0]) for line in lines[3:]]
        assert divisor > 0
        monkeys.append((items, *match.groups(), divisor, yes, no))
    modulus = lcm(*(m[3] for m in monkeys))
    counts = [0] * len(monkeys)
    for _ in range(rounds):
        for i, (items, op, operand, divisor, yes, no) in enumerate(monkeys):
            while items:
                old = items.popleft()
                arg = old if operand == "old" else int(operand)
                value = old + arg if op == "+" else old * arg
                value = value // 3 if relief else value % modulus
                target = yes if value % divisor == 0 else no
                assert 0 <= target < len(monkeys)
                monkeys[target][0].append(value)
                counts[i] += 1
    a, b = sorted(counts)[-2:]
    return a * b


def solve(source, part):
    return business(source, 20 if part == 1 else 10000, part == 1)
