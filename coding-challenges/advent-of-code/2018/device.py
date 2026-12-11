"""The register device shared by days 16, 19 and 21."""

import re

OPS = "addr addi mulr muli banr bani borr bori setr seti gtir gtri gtrr eqir eqri eqrr".split()


def apply(op, a, b, c, r):
    if not 0 <= c < len(r):
        raise ValueError("invalid destination")
    if op in (0, 1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 14, 15) and not 0 <= a < len(r):
        raise ValueError("invalid register A")
    if op in (0, 2, 4, 6, 10, 12, 13, 15) and not 0 <= b < len(r):
        raise ValueError("invalid register B")
    x = r[a] if op in (0, 1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 14, 15) else a
    y = r[b] if op in (0, 2, 4, 6, 10, 12, 13, 15) else b
    r[c] = (
        x + y
        if op < 2
        else x * y
        if op < 4
        else x & y
        if op < 6
        else x | y
        if op < 8
        else x
        if op < 10
        else int(x > y)
        if op < 13
        else int(x == y)
    )


def numbers(line):
    integer = r"-?\d+"
    if line.startswith(("Before:", "After:")):
        if not re.fullmatch(
            r"(?:Before|After):\s*\[\s*"
            + integer
            + (r"\s*,\s*" + integer) * 3
            + r"\s*\]",
            line,
        ):
            raise ValueError("invalid sample register list")
    elif not re.fullmatch(r"\s*" + integer + (r"\s+" + integer) * 3 + r"\s*", line):
        raise ValueError("invalid instruction")
    return list(map(int, re.findall(integer, line)))


def mapping(masks):
    answers = []

    def search(assigned, used):
        if len(answers) > 1:
            return
        remaining = [i for i in range(16) if assigned[i] < 0]
        if not remaining:
            answers.append(assigned[:])
            return
        i = min(remaining, key=lambda j: (masks[j] & ~used).bit_count())
        for op in range(16):
            if masks[i] & (1 << op) and not used & (1 << op):
                assigned[i] = op
                search(assigned, used | (1 << op))
                assigned[i] = -1

    search([-1] * 16, 0)
    if len(answers) != 1:
        raise ValueError("opcode mapping must have exactly one bijection")
    return answers[0]


def day16(source, part):
    lines = [line.strip() for line in source.splitlines() if line.strip()]
    masks, program, count = [65535] * 16, [], 0
    i = 0
    while i < len(lines):
        if lines[i].startswith("Before:"):
            if i + 2 >= len(lines) or ":" in lines[i + 1]:
                raise ValueError("invalid sample")
            before, ins, after = map(numbers, lines[i : i + 3])
            if (
                len(before) != 4
                or len(after) != 4
                or len(ins) != 4
                or not lines[i + 2].startswith("After:")
            ):
                raise ValueError("invalid sample")
            code, a, b, c = ins
            if not 0 <= code < 16 or not 0 <= c < 4:
                raise ValueError("invalid opcode")
            matches = 0
            for op in range(16):
                r = before[:]
                try:
                    apply(op, a, b, c, r)
                    if r == after:
                        matches |= 1 << op
                except ValueError:
                    pass
            count += matches.bit_count() >= 3
            masks[code] &= matches
            i += 3
        else:
            if ":" in lines[i]:
                raise ValueError("unexpected sample label")
            ins = numbers(lines[i])
            if len(ins) != 4 or not 0 <= ins[0] < 16 or not 0 <= ins[3] < 4:
                raise ValueError("invalid instruction")
            program.append(ins)
            i += 1
    if part == 1:
        return count
    table, r = mapping(masks), [0] * 4
    for code, a, b, c in program:
        apply(table[code], a, b, c, r)
    return r[0]


def parse(source):
    lines = [line.split() for line in source.splitlines() if line.strip()]
    if not lines or len(lines[0]) != 2 or lines[0][0] != "#ip":
        raise ValueError("missing ip binding")
    ip = int(lines[0][1])
    if not 0 <= ip < 6:
        raise ValueError("invalid ip")
    program = []
    for line in lines[1:]:
        if len(line) != 4 or line[0] not in OPS:
            raise ValueError("invalid instruction")
        ins = (OPS.index(line[0]), *map(int, line[1:]))
        apply(*ins, [0] * 6)
        program.append(ins)
    return ip, program


def accelerate(p, pc, ip, r):
    # Match the entire divisor loop, including every jump and distinct register.
    if pc + 15 <= len(p):
        _, _, _, x = p[pc]
        _, _, _, y = p[pc + 1]
        _, _, _, t = p[pc + 2]
        n = p[pc + 3][2]
        acc = p[pc + 6][3]
        expected = [
            (9, 1, 0, x),
            (9, 1, 0, y),
            (2, x, y, t),
            (15, t, n, t),
            (0, t, ip, ip),
            (1, ip, 1, ip),
            (0, x, acc, acc),
            (1, y, 1, y),
            (12, y, n, t),
            (0, ip, t, ip),
            (9, pc + 1, 0, ip),
            (1, x, 1, x),
            (12, x, n, t),
            (0, t, ip, ip),
            (9, pc, 0, ip),
        ]
        # seti ignores B, so normalise it before comparing.
        block = [(op, a, 0 if op == 9 else b, c) for op, a, b, c in p[pc : pc + 15]]
        if len({ip, x, y, t, n, acc}) == 6 and block == expected and r[n] > 0:
            target = r[n]
            d = 1
            while d * d <= target:
                if target % d == 0:
                    r[acc] += d
                    if d * d != target:
                        r[acc] += target // d
                d += 1
            r[x] = r[y] = target + 1
            r[t], r[ip] = 1, pc + 14
            return pc + 15
    # Exact transition for the division-by-256 loop used by day 21.
    if pc + 11 <= len(p):
        q, t, n = p[pc][3], p[pc + 1][3], p[pc + 3][2]
        expected = [
            (9, 0, 0, q),
            (1, q, 1, t),
            (3, t, 256, t),
            (12, t, n, t),
            (0, t, ip, ip),
            (1, ip, 1, ip),
            (9, pc + 8, 0, ip),
            (1, q, 1, q),
            (9, pc, 0, ip),
            (8, q, 0, n),
            p[pc + 10],
        ]
        block = [
            (op, a, 0 if op in (8, 9) else b, c) for op, a, b, c in p[pc : pc + 11]
        ]
        expected[-1] = (9, p[pc + 10][1], 0, ip)
        if len({ip, q, t, n}) == 4 and block == expected and r[n] >= 0:
            r[q], r[t] = r[n] // 256, 1
            r[n] = r[q]
            r[ip] = p[pc + 10][1]
            return r[ip] + 1
    return None


def day19(source, part, fast=True):
    ip, p = parse(source)
    r, pc = [part - 1, 0, 0, 0, 0, 0], 0
    while 0 <= pc < len(p):
        r[ip] = pc
        jump = accelerate(p, pc, ip, r) if fast else None
        if jump is not None:
            pc = jump
        else:
            apply(*p[pc], r)
            pc = r[ip] + 1
    return r[0]


def day21(source, part):
    ip, p = parse(source)
    watches = [
        i for i, (op, a, b, c) in enumerate(p) if op == 15 and (a == 0) != (b == 0)
    ]
    if len(watches) != 1 or ip == 0:
        raise ValueError("expected one halting comparison")
    watch = watches[0]
    _, a, b, flag = p[watch]
    other = b if a == 0 else a
    if (
        watch + 1 >= len(p)
        or p[watch + 1] not in ((0, flag, ip, ip), (0, ip, flag, ip))
        or flag in (0, ip)
    ):
        raise ValueError("comparison must branch directly to halt")
    exit_pc, exits = watch + 3, set()
    while 0 <= exit_pc < len(p):
        op, a, _, c = p[exit_pc]
        if exit_pc in exits or op != 9 or c != ip:
            raise ValueError("true branch must unconditionally halt")
        exits.add(exit_pc)
        exit_pc = a + 1
    for i, (op, a, b, c) in enumerate(p):
        reads_a = op in (0, 1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 14, 15)
        reads_b = op in (0, 2, 4, 6, 10, 12, 13, 15)
        if c == 0 or i != watch and (reads_a and a == 0 or reads_b and b == 0):
            raise ValueError("register zero must only be read by the halt comparison")
    r, pc, states, values, last = [0] * 6, 0, set(), set(), None
    while 0 <= pc < len(p):
        r[ip] = pc
        if pc == watch:
            state = tuple(r)
            if state in states:
                if last is None:
                    raise ValueError("no nonnegative halting value")
                return last
            states.add(state)
            if r[other] >= 0 and r[other] not in values:
                if last is None or part == 2:
                    last = r[other]
                values.add(r[other])
            r[flag] = 0
            pc += 1
            continue
        jump = accelerate(p, pc, ip, r)
        if jump is not None:
            pc = jump
        else:
            apply(*p[pc], r)
            pc = r[ip] + 1
    raise ValueError("false continuation must reach a repeating checkpoint state")


def solve(source, day, part):
    return {16: day16, 19: day19, 21: day21}[day](source, part)


def self_test():
    assert day16("Before: [3, 2, 1, 1]\n9 2 1 2\nAfter: [3, 2, 2, 1]", 1) == 1
    assert mapping([3 if i == 1 else 1 << i for i in range(16)]) == list(range(16))
    assert day19("#ip 5\nseti 7 0 0", 1) == 7
    assert (
        day21("#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5", 1)
        == 1
    )
    assert (
        day21("#ip 5\naddi 1 1 1\nbani 1 3 1\neqrr 1 0 2\naddr 2 5 5\nseti -1 0 5", 2)
        == 0
    )
    duplicate = "#ip 5\nseti 0 0 2\nseti 1 0 1\ngtri 2 1 3\naddr 1 3 1\neqrr 1 0 3\naddr 3 5 5\nseti 7 0 5\nseti 99 0 5\naddi 2 1 2\ngtri 2 2 3\naddr 3 5 5\nseti 0 0 5\nseti 0 0 2\nseti 0 0 5"
    assert day21(duplicate, 1) == 1
    assert day21(duplicate, 2) == 2
    divisor = "#ip 5\nseti 6 0 4\nseti 1 0 1\nseti 1 0 2\nmulr 1 2 3\neqrr 3 4 3\naddr 3 5 5\naddi 5 1 5\naddr 1 0 0\naddi 2 1 2\ngtrr 2 4 3\naddr 5 3 5\nseti 2 0 5\naddi 1 1 1\ngtrr 1 4 3\naddr 3 5 5\nseti 1 0 5\naddi 0 1000 0\nseti 99 0 5"
    assert day19(divisor, 2) == day19(divisor, 2, False) == 1013
    division = "#ip 5\nseti 1000000000000 0 1\nseti 0 0 2\naddi 2 1 3\nmuli 3 256 3\ngtrr 3 1 3\naddr 3 5 5\naddi 5 1 5\nseti 9 0 5\naddi 2 1 2\nseti 1 0 5\nsetr 2 0 1\nseti 11 0 5\neqrr 1 0 3\naddr 3 5 5\nseti 0 0 5"
    assert day21(division, 1) == 3906250000
    assert day21(division, 2) == 0
