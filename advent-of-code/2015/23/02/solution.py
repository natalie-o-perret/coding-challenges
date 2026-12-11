from pathlib import Path


def execute(source, initial_a=0):
    program = []
    for line in source.splitlines():
        parts = line.replace(",", " ").split()
        if not parts:
            continue
        op = parts[0]
        if op in ("hlf", "tpl", "inc") and len(parts) == 2 and parts[1] in ("a", "b"):
            program.append((op, parts[1], 0))
        elif op == "jmp" and len(parts) == 2:
            program.append((op, "a", int(parts[1])))
        elif op in ("jie", "jio") and len(parts) == 3 and parts[1] in ("a", "b"):
            program.append((op, parts[1], int(parts[2])))
        else:
            raise ValueError(f"Invalid instruction: {line}")
    assert initial_a >= 0
    registers = {"a": initial_a, "b": 0}
    ip = 0
    while 0 <= ip < len(program):
        op, reg, offset = program[ip]
        step = 1
        if op == "hlf":
            registers[reg] //= 2
        elif op == "tpl":
            registers[reg] *= 3
        elif op == "inc":
            registers[reg] += 1
        elif (
            op == "jmp"
            or (op == "jie" and registers[reg] % 2 == 0)
            or (op == "jio" and registers[reg] == 1)
        ):
            step = offset
        ip += step
    return registers["a"], registers["b"]


assert execute("inc a\njio a, +2\ntpl a\ninc a\n") == (2, 0)
assert execute("inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n") == (1, 1)
assert execute("jie a, +2\ninc b\ninc b\n") == (0, 1)
assert execute("jie a, +2\ninc b\ninc b\n", 1) == (1, 2)
assert execute("jmp -1\ninc b\n") == (0, 0)
assert execute("jio a, +2\ninc b\ninc b\n") == (0, 2)
assert execute("jio a, +2\ninc b\ninc b\n", 1) == (1, 1)
print(f"Python: {execute(Path('../input.txt').read_text(), 1)[1]}")
