def evaluate(text, advanced):
    tokens = []
    i = 0
    while i < len(text):
        c = text[i]
        if c.isspace():
            i += 1
        elif c.isascii() and c.isdigit():
            j = i + 1
            while j < len(text) and text[j].isascii() and text[j].isdigit():
                j += 1
            tokens.append(int(text[i:j]))
            i = j
        elif c in "+*()":
            tokens.append(c)
            i += 1
        else:
            raise ValueError("Invalid arithmetic token")
    position = 0

    def expression(minimum=0):
        nonlocal position
        if position == len(tokens):
            raise ValueError("Missing operand")
        token = tokens[position]
        position += 1
        if isinstance(token, int):
            value = token
        elif token == "(":
            value = expression()
            if position == len(tokens) or tokens[position] != ")":
                raise ValueError("Missing closing parenthesis")
            position += 1
        else:
            raise ValueError("Expected operand")
        while position < len(tokens) and tokens[position] in ("+", "*"):
            op = tokens[position]
            precedence = 2 if advanced and op == "+" else 1
            if precedence < minimum:
                break
            position += 1
            right = expression(precedence + 1)
            value = value + right if op == "+" else value * right
        return value

    result = expression()
    if position != len(tokens):
        raise ValueError("Trailing arithmetic tokens")
    return result


def solve(source, part):
    lines = source.splitlines()
    if not lines or any(not line.strip() for line in lines):
        raise ValueError("Expected expressions")
    return sum(evaluate(line, part == 2) for line in lines)


def check():
    assert solve("1 + 2 * 3 + 4 * 5 + 6", 1) == 71
    assert solve("1 + 2 * 3 + 4 * 5 + 6", 2) == 231
    assert solve("12 * (3 + 4)", 2) == 84
    for text in ("", "1 +", "(2", "1 2", "2 / 3"):
        try:
            solve(text, 1)
        except ValueError:
            pass
        else:
            raise AssertionError(text)
