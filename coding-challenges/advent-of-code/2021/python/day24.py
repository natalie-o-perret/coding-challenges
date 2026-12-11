REGISTERS = "wxyz"


def parse(source):
    instructions = []
    for line in source.splitlines():
        if not line.strip():
            continue
        tokens = line.split()
        if (
            tokens[0] not in ("inp", "add", "mul", "div", "mod", "eql")
            or len(tokens) != (2 if tokens[0] == "inp" else 3)
            or tokens[1] not in REGISTERS
            or len(tokens[1]) != 1
        ):
            raise ValueError("invalid ALU instruction")
        if len(tokens) == 3 and not (len(tokens[2]) == 1 and tokens[2] in REGISTERS):
            int(tokens[2])
        instructions.append(tuple(tokens))
    if not instructions or not any(
        instruction[0] == "inp" for instruction in instructions
    ):
        raise ValueError("ALU program needs input")
    return instructions


def execute(program, inputs, initial=(0, 0, 0, 0)):
    values = list(initial)
    cursor = 0
    for instruction in program:
        operation, name = instruction[:2]
        target = REGISTERS.index(name)
        if operation == "inp":
            if cursor >= len(inputs) or not 1 <= inputs[cursor] <= 9:
                raise ValueError("invalid model digit")
            values[target] = inputs[cursor]
            cursor += 1
            continue
        operand = instruction[2]
        right = (
            values[REGISTERS.index(operand)]
            if len(operand) == 1 and operand in REGISTERS
            else int(operand)
        )
        left = values[target]
        if operation == "add":
            values[target] = left + right
        elif operation == "mul":
            values[target] = left * right
        elif operation == "div":
            if right == 0:
                raise ValueError("division by zero")
            values[target] = (abs(left) // abs(right)) * (
                -1 if (left < 0) != (right < 0) else 1
            )
        elif operation == "mod":
            if left < 0 or right <= 0:
                raise ValueError("invalid ALU modulus")
            values[target] = left % right
        else:
            values[target] = int(left == right)
    if cursor != len(inputs):
        raise ValueError("unused model digits")
    return tuple(values)


def monad(program, largest):
    pattern = [
        "inp w",
        "mul x 0",
        "add x z",
        "mod x 26",
        None,
        None,
        "eql x w",
        "eql x 0",
        "mul y 0",
        "add y 25",
        "mul y x",
        "add y 1",
        "mul z y",
        "mul y 0",
        "add y w",
        None,
        "mul y x",
        "add z y",
    ]
    if len(program) % 18:
        return None
    parameters = []
    for offset in range(0, len(program), 18):
        block = program[offset : offset + 18]
        if any(
            expected is not None and tuple(expected.split()) != actual
            for expected, actual in zip(pattern, block)
        ):
            return None
        if any(
            block[i][:2] != expected
            for i, expected in (
                (4, ("div", "z")),
                (5, ("add", "x")),
                (15, ("add", "y")),
            )
        ):
            return None
        try:
            a, b, c = (int(block[i][2]) for i in (4, 5, 15))
        except ValueError:
            return None
        if a not in (1, 26) or not 0 <= c <= 16 or a == 1 and not (b > 9 or b <= -25):
            return None
        parameters.append((a, b, c))
    stack, pairs = [], []
    for i, (a, b, c) in enumerate(parameters):
        if a == 1:
            stack.append((i, c))
        elif stack:
            earlier, previous = stack.pop()
            pairs.append((earlier, i, previous + b))
        else:
            return None
    if stack:
        return None
    digits = [0] * len(parameters)
    for earlier, later, delta in pairs:
        low, high = max(1, 1 - delta), min(9, 9 - delta)
        if low > high:
            raise ValueError("MONAD has no accepted model number")
        digits[earlier] = high if largest else low
        digits[later] = digits[earlier] + delta
    return "".join(map(str, digits))


def solve(source, part):
    program = parse(source)
    largest = part == 1
    model = monad(program, largest)
    if model is None:
        first = next(
            i for i, instruction in enumerate(program) if instruction[0] == "inp"
        )
        initial = execute(program[:first], [])
        blocks = []
        for instruction in program[first:]:
            if instruction[0] == "inp":
                blocks.append([])
            blocks[-1].append(instruction)
        states = {initial: ""}
        # Exact state merging handles other ALU programs without assuming MONAD layout.
        for block in blocks:
            following = {}
            for state, prefix in states.items():
                for digit in range(1, 10):
                    try:
                        result = execute(block, [digit], state)
                    except ValueError:
                        continue
                    candidate = prefix + str(digit)
                    if result not in following or (
                        candidate > following[result]
                        if largest
                        else candidate < following[result]
                    ):
                        following[result] = candidate
            states = following
        models = [prefix for state, prefix in states.items() if state[3] == 0]
        if not models:
            raise ValueError("ALU has no accepted model number")
        model = (max if largest else min)(models)
    if execute(program, list(map(int, model)))[3] != 0:
        raise ValueError("model failed ALU verification")
    return int(model)
