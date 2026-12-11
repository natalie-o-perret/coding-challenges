import re


def parse(text):
    match = re.fullmatch(
        r"Register A: (\d+)\s+Register B: (\d+)\s+Register C: (\d+)\s+Program: ([0-7](?:,[0-7])*)\s*",
        text,
    )
    if not match:
        raise ValueError("Invalid VM input")
    a, b, c = map(int, match.group(1, 2, 3))
    program = list(map(int, match[4].split(",")))
    assert len(program) % 2 == 0
    assert all(
        v != 7 for op, v in zip(program[::2], program[1::2]) if op in (0, 2, 5, 6, 7)
    )
    return a, b, c, program


def run(program, a, b, c, cap=None):
    ip, output, seen = 0, [], set()
    while ip < len(program):
        state = ip, a, b, c
        if state in seen:
            return None
        seen.add(state)
        if ip + 1 >= len(program):
            raise ValueError("Truncated instruction")
        op, v = program[ip : ip + 2]
        if op in (0, 2, 5, 6, 7) and v == 7:
            raise ValueError("Invalid combo operand")
        combo = v if v < 4 else (a, b, c)[v - 4] if v < 7 else None

        divided = 0 if combo is None or combo >= a.bit_length() else a >> combo

        if op == 0:
            a = divided
        elif op == 1:
            b ^= v
        elif op == 2:
            b = combo % 8
        elif op == 3:
            if a:
                ip = v
                continue
        elif op == 4:
            b ^= c
        elif op == 5:
            output.append(combo % 8)
            if cap is not None and len(output) > cap:
                return None
        elif op == 6:
            b = divided
        elif op == 7:
            c = divided
        else:
            raise ValueError("Invalid opcode")
        ip += 2
    return output


def loop_shift(program):
    if program[-2:] != [3, 0]:
        return 0
    assigned, shifts, outputs = set(), [], 0
    for op, v in zip(program[:-2:2], program[1:-2:2]):
        if op == 3 or op in (0, 2, 5, 6, 7) and v in (5, 6) and v not in assigned:
            return 0
        if op == 1 and 5 not in assigned or op == 4 and not {5, 6} <= assigned:
            return 0
        if op == 0:
            if v not in (1, 2, 3):
                return 0
            shifts.append(v)
        if op in (1, 2, 4, 6):
            assigned.add(5)
        if op == 7:
            assigned.add(6)
        outputs += op == 5
    return shifts[0] if len(shifts) == 1 and outputs == 1 else 0


def quine(program, b, c):
    shift = loop_shift(program)
    if shift:
        # A loses exactly shift bits per pass and B/C have no incoming reads, so each upper chunk reproduces the output suffix.
        candidates = [0]
        for i in range(len(program) - 1, -1, -1):
            candidates = [
                a
                for high in candidates
                for low in range(1 << shift)
                if run(program, a := (high << shift) | low, b, c, len(program) - i)
                == program[i:]
            ]
            if not candidates:
                raise ValueError("No quine")
        answer = min(candidates)
    else:
        # shortcut: unusual loops use exhaustive search, add symbolic execution if a non-contracting input needs speed.
        answer = 1
        while run(program, answer, b, c, len(program)) != program:
            answer += 1
    assert run(program, answer, b, c) == program
    return answer


def solve(text, part):
    a, b, c, program = parse(text)
    if part == 2:
        return str(quine(program, b, c))
    result = run(program, a, b, c)
    if result is None:
        raise ValueError("Non-terminating program")
    return ",".join(map(str, result))
