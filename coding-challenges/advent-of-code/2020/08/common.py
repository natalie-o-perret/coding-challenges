import re


def solve(text, part):
    program = []
    for line in text.splitlines():
        match = re.fullmatch(r"(acc|jmp|nop) ([+-][0-9]+)", line)
        if not match:
            raise ValueError("invalid instruction")
        program.append((match[1], int(match[2])))
    if not program:
        raise ValueError("empty program")

    def run(flip=-1):
        pc = acc = 0
        seen = set()
        while 0 <= pc < len(program) and pc not in seen:
            seen.add(pc)
            op, n = program[pc]
            if pc == flip:
                op = "nop" if op == "jmp" else "jmp"
            if op == "acc":
                acc += n
            pc += n if op == "jmp" else 1
        return pc == len(program), acc, pc

    if part == 1:
        _, acc, pc = run()
        if not 0 <= pc <= len(program):
            raise ValueError("program counter outside program")
        return acc
    for i, (op, _) in enumerate(program):
        if op != "acc":
            done, acc, _ = run(i)
            if done:
                return acc
    raise ValueError("no single-instruction repair")
