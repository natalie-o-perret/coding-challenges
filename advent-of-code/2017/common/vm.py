"""Register-machine semantics shared by days 18 and 23."""

import re
from collections import deque


def parse(source):
    program = []
    for line in source.splitlines():
        parts = line.split()
        if not parts:
            continue
        op = parts[0]
        if op not in ("snd", "rcv", "set", "add", "sub", "mul", "mod", "jgz", "jnz"):
            raise ValueError("Invalid instruction")
        if len(parts) != (2 if op in ("snd", "rcv") else 3):
            raise ValueError("Invalid instruction arity")
        args = []
        for token in parts[1:]:
            if re.fullmatch(r"[a-z]", token):
                args.append(token)
            elif re.fullmatch(r"[+-]?[0-9]+", token):
                args.append(int(token))
            else:
                raise ValueError("Invalid operand")
        if op in ("set", "add", "sub", "mul", "mod") and not isinstance(args[0], str):
            raise ValueError("Destination must be a register")
        program.append((op, *args, *([0] if len(args) == 1 else [])))
    return program


def value(arg, registers):
    return registers.get(arg, 0) if isinstance(arg, str) else arg


def advance(instruction, registers, ip):
    op, x, y = instruction
    a, b = value(x, registers), value(y, registers)
    if op == "set":
        registers[x] = b
    elif op == "add":
        registers[x] = a + b
    elif op == "sub":
        registers[x] = a - b
    elif op == "mul":
        registers[x] = a * b
    elif op == "mod":
        if b == 0:
            raise ValueError("Modulo by zero")
        # Remainder follows truncation towards zero, including negative operands.
        registers[x] = (abs(a) % abs(b)) * (-1 if a < 0 else 1)
    elif op in ("jgz", "jnz"):
        if (op == "jgz" and a > 0) or (op == "jnz" and a != 0):
            return ip + b
    else:
        raise ValueError("Unexpected message instruction")
    return ip + 1


def recover(source):
    program, registers = parse(source), {}
    ip, sound = 0, None
    while 0 <= ip < len(program):
        instruction = program[ip]
        op, x, _ = instruction
        if op == "snd":
            sound = value(x, registers)
            ip += 1
        elif op == "rcv":
            if value(x, registers) != 0:
                if sound is None:
                    raise ValueError("Recovery before sound")
                return sound
            ip += 1
        else:
            ip = advance(instruction, registers, ip)
    raise ValueError("Program terminated without recovery")


def duet(source):
    program = parse(source)
    if any(op == "rcv" and not isinstance(x, str) for op, x, _ in program):
        raise ValueError("Receive destination must be a register")
    registers = [{"p": 0}, {"p": 1}]
    queues = [deque(), deque()]
    ips, sent = [0, 0], [0, 0]
    while True:
        progress = False
        for p in (0, 1):
            ip = ips[p]
            if not 0 <= ip < len(program):
                continue
            instruction = program[ip]
            op, x, _ = instruction
            if op == "rcv":
                if not queues[p]:
                    continue
                registers[p][x] = queues[p].popleft()
                ips[p] += 1
            elif op == "snd":
                queues[1 - p].append(value(x, registers[p]))
                sent[p] += 1
                ips[p] += 1
            else:
                ips[p] = advance(instruction, registers[p], ip)
            progress = True
        if not progress:
            return sent[1]


def execute(program, initial_a):
    if any(ins[0] in ("snd", "rcv") for ins in program):
        raise ValueError("Message instruction in coprocessor")
    registers, ip, multiplications = {"a": initial_a}, 0, 0
    while 0 <= ip < len(program):
        instruction = program[ip]
        multiplications += instruction[0] == "mul"
        ip = advance(instruction, registers, ip)
    return multiplications, registers.get("h", 0)


def mul_count(source):
    return execute(parse(source), 0)[0]


TEMPLATE = """set b 0
set c b
jnz a 2
jnz 1 5
mul b 0
sub b 0
set c b
sub c 0
set f 1
set d 2
set e 2
set g d
mul g e
sub g b
jnz g 2
set f 0
sub e -1
set g e
sub g b
jnz g -8
sub d -1
set g d
sub g b
jnz g -13
jnz f 2
sub h -1
set g b
sub g c
jnz g 2
jnz 1 3
sub b 0
jnz 1 -23"""


def composite(n):
    divisor = 2
    while divisor <= n // divisor:
        if n % divisor == 0:
            return True
        divisor += 1
    return False


def coprocessor(source):
    program = parse(source)
    template = parse(TEMPLATE)
    varying = {0, 4, 5, 7, 30}
    matches = len(program) == len(template) and all(
        ins[:2] == expected[:2]
        and (isinstance(ins[2], int) if i in varying else ins[2] == expected[2])
        for i, (ins, expected) in enumerate(zip(program, template))
    )
    if matches:
        start = program[0][2] * program[4][2] - program[5][2]
        end, step = start - program[7][2], -program[30][2]
        # The complete template and terminating bounds prove the factor-loop rewrite.
        if start >= 3 and end >= start and step > 0 and (end - start) % step == 0:
            return sum(composite(n) for n in range(start, end + 1, step))
    return execute(program, 1)[1]
