import re
from pathlib import Path


def operand(token):
    if re.fullmatch(r"[a-z]+", token):
        return
    if re.fullmatch(r"[0-9]+", token) and int(token) <= 65535:
        return
    raise ValueError(f"Invalid operand: {token}")


def parse(source):
    circuit = {}
    for line in source.splitlines():
        if not line.strip():
            continue
        tokens = line.split()
        if (
            len(tokens) < 3
            or tokens[-2] != "->"
            or not re.fullmatch(r"[a-z]+", tokens[-1])
        ):
            raise ValueError(f"Invalid instruction: {line}")
        expression, wire = tokens[:-2], tokens[-1]
        if len(expression) == 1:
            operand(expression[0])
        elif len(expression) == 2 and expression[0] == "NOT":
            operand(expression[1])
        elif len(expression) == 3 and expression[1] in (
            "AND",
            "OR",
            "LSHIFT",
            "RSHIFT",
        ):
            operand(expression[0])
            operand(expression[2])
        else:
            raise ValueError(f"Invalid expression: {line}")
        if wire in circuit:
            raise ValueError(f"Duplicate wire: {wire}")
        circuit[wire] = expression
    return circuit


def evaluate(circuit):
    cache, visiting = {}, set()

    def resolve(wire):
        if wire.isascii() and wire.isdigit():
            return int(wire)
        if wire in cache:
            return cache[wire]
        if wire in visiting:
            raise ValueError(f"Circuit cycle at {wire}")
        if wire not in circuit:
            raise ValueError(f"Missing wire: {wire}")
        visiting.add(wire)
        expression = circuit[wire]
        if len(expression) == 1:
            value = resolve(expression[0])
        elif len(expression) == 2:
            value = ~resolve(expression[1])
        else:
            left, right = resolve(expression[0]), resolve(expression[2])
            match expression[1]:
                case "AND":
                    value = left & right
                case "OR":
                    value = left | right
                case "LSHIFT":
                    value = left << right if right < 16 else 0
                case "RSHIFT":
                    value = left >> right if right < 16 else 0
        visiting.remove(wire)
        cache[wire] = value & 65535
        return cache[wire]

    for wire in circuit:
        resolve(wire)
    return cache


def solve(source):
    circuit = parse(source)
    circuit["b"] = [str(evaluate(circuit)["a"])]
    return evaluate(circuit)["a"]


sample = evaluate(
    parse(
        "123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i"
    )
)
assert [sample[wire] for wire in "defghi"] == [72, 507, 492, 114, 65412, 65079]
assert solve("b LSHIFT 1 -> a\n1 -> b") == 4
assert solve("65535 LSHIFT 1 -> a") == 65534
assert solve("1 LSHIFT 16 -> a") == 0
assert solve("NOT 65535 -> a") == 0

print(f"Python: {solve(Path('../input.txt').read_text())}")
