import re


def checksum(source):
    header = re.fullmatch(
        r"Begin in state ([A-Z]+)\.\s+Perform a diagnostic checksum after (\d+) steps\.\s*(.*)",
        source.strip(),
        re.S,
    )
    if not header:
        raise ValueError("Invalid blueprint header")
    state, steps, rest = header.groups()
    pattern = r"In state ([A-Z]+):\s+If the current value is 0:\s+- Write the value ([01])\.\s+- Move one slot to the (left|right)\.\s+- Continue with state ([A-Z]+)\.\s+If the current value is 1:\s+- Write the value ([01])\.\s+- Move one slot to the (left|right)\.\s+- Continue with state ([A-Z]+)\."
    rules = {}
    offset = 0
    while offset < len(rest):
        match = re.compile(pattern).match(rest, offset)
        if not match:
            raise ValueError("Invalid state block")
        name, w0, d0, n0, w1, d1, n1 = match.groups()
        if name in rules:
            raise ValueError("Duplicate state")
        rules[name] = [
            (int(w0), -1 if d0 == "left" else 1, n0),
            (int(w1), -1 if d1 == "left" else 1, n1),
        ]
        offset = match.end()
        while offset < len(rest) and rest[offset].isspace():
            offset += 1
    if state not in rules or any(
        n not in rules for pair in rules.values() for _, _, n in pair
    ):
        raise ValueError("Undefined state")
    tape, position = set(), 0
    for _ in range(int(steps)):
        write, direction, state = rules[state][position in tape]
        if write:
            tape.add(position)
        else:
            tape.discard(position)
        position += direction
    return len(tape)


TEST = "Begin in state A.\nPerform a diagnostic checksum after 2 steps.\n\nIn state A:\n  If the current value is 0:\n    - Write the value 1.\n    - Move one slot to the right.\n    - Continue with state A.\n  If the current value is 1:\n    - Write the value 0.\n    - Move one slot to the left.\n    - Continue with state A.\n"
assert checksum(TEST) == 2
print(f"Python: {checksum(open('../input.txt').read())}")
