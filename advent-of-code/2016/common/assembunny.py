"""Shared, self-modifying assembunny for days 12, 23 and 25."""


def parse(text):
    code = []
    for line in text.splitlines():
        words = line.split()
        if not words:
            continue
        op, *args = words
        if op not in {"cpy", "inc", "dec", "jnz", "tgl", "out"}:
            raise ValueError(f"Unknown instruction: {line}")
        if len(args) != (2 if op in {"cpy", "jnz"} else 1):
            raise ValueError(f"Invalid instruction: {line}")
        code.append(
            (
                op,
                *(arg if arg in "abcd" and len(arg) == 1 else int(arg) for arg in args),
            )
        )
    if not code:
        raise ValueError("Empty program")
    return code


def execute(text, initial_a=0, initial_c=0, clock=False, optimise=True):
    code = parse(text)
    registers = {"a": initial_a, "b": 0, "c": initial_c, "d": 0}
    ip = emitted = expected = 0
    seen = {}

    def value(arg):
        return registers[arg] if isinstance(arg, str) else arg

    while 0 <= ip < len(code):
        if clock:
            state = (ip, tuple(registers.values()), tuple(code), expected)
            if state in seen:
                return registers["a"], emitted > seen[state]
            seen[state] = emitted
        if optimise and ip + 5 < len(code):
            p, q, r, s, t, u = code[ip : ip + 6]
            if (
                p[0] == "cpy"
                and q[0] == "inc"
                and r[0] == "dec"
                and s == ("jnz", r[1], -2)
                and t[0] == "dec"
                and u == ("jnz", t[1], -5)
                and p[2] == r[1]
                and all(isinstance(x, str) for x in (q[1], r[1], t[1]))
                and len({q[1], r[1], t[1]}) == 3
                and p[1] not in {q[1], r[1], t[1]}
                and value(p[1]) > 0
                and value(t[1]) > 0
            ):
                # Only collapse a terminating loop in the current, possibly toggled code.
                registers[q[1]] += value(p[1]) * value(t[1])
                registers[r[1]] = registers[t[1]] = 0
                ip += 6
                continue
        if optimise and ip + 2 < len(code):
            p, q, r = code[ip : ip + 3]
            if (
                p[0] == "inc"
                and q[0] == "dec"
                and r == ("jnz", q[1], -2)
                and p[1] in registers
                and q[1] in registers
                and p[1] != q[1]
                and value(q[1]) > 0
            ):
                registers[p[1]] += value(q[1])
                registers[q[1]] = 0
                ip += 3
                continue
        op, x, *rest = code[ip]
        jump = 1
        if op == "cpy" and rest[0] in registers:
            registers[rest[0]] = value(x)
        elif op in {"inc", "dec"} and x in registers:
            registers[x] += 1 if op == "inc" else -1
        elif op == "jnz" and value(x) != 0:
            jump = value(rest[0])
        elif op == "tgl":
            target = ip + value(x)
            if 0 <= target < len(code):
                old, *args = code[target]
                new = (
                    ("dec" if old == "inc" else "inc")
                    if len(args) == 1
                    else ("cpy" if old == "jnz" else "jnz")
                )
                code[target] = (new, *args)
        elif op == "out" and clock:
            if value(x) != expected:
                return registers["a"], False
            expected = 1 - expected
            emitted += 1
        ip += jump
    return registers["a"], False


def run(text, initial_a=0, initial_c=0):
    return execute(text, initial_a, initial_c)[0]


def solve(text, initial_c):
    return run(text, initial_c=initial_c)


def is_clock(text, seed):
    return execute(text, seed, clock=True)[1]


def clock_seed(text):
    seed = 1
    while not is_clock(text, seed):
        seed += 1
    return seed


def self_test():
    assert solve("cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a", 0) == 42
    assert run("cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a") == 3
    assert run("cpy 1 2\ninc 2\ninc a") == 1
    assert run("inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807") == 2
    for code in (
        "cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
        "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a",
        "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5",
    ):
        assert execute(code)[0] == execute(code, optimise=False)[0]
    assert is_clock("out 0\nout 1\njnz 1 -2", 1)
    assert not is_clock("out 0\nout 1", 1)
    assert not is_clock("out 0\nout 1\ntgl -2\njnz 1 -3", 1)
    assert not is_clock("jnz 1 0", 1)
    assert not is_clock("cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0", 1)
    assert clock_seed("dec a\nout a\ninc a\nout a\njnz 1 -4") == 1
    assert clock_seed("out 0\nout 1\njnz 1 -2") == 1
