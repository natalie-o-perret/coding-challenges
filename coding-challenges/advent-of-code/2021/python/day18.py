import json


def parse(source):
    result = []

    def visit(value, depth):
        if type(value) is int and value >= 0:
            result.append((value, depth))
        elif isinstance(value, list) and len(value) == 2:
            visit(value[0], depth + 1)
            visit(value[1], depth + 1)
        else:
            raise ValueError("invalid snailfish number")

    value = json.loads(source)
    if not isinstance(value, list):
        raise ValueError("snailfish root must be a pair")  # noqa: TRY004 - malformed JSON value, not a bad argument type
    visit(value, 0)
    return result


def add(left, right):
    values = [(value, depth + 1) for value, depth in left + right]
    while True:
        for i in range(len(values) - 1):
            value, depth = values[i]
            following, next_depth = values[i + 1]
            if depth > 4 and depth == next_depth:
                if i:
                    previous, previous_depth = values[i - 1]
                    values[i - 1] = (previous + value, previous_depth)
                if i + 2 < len(values):
                    after, after_depth = values[i + 2]
                    values[i + 2] = (after + following, after_depth)
                values[i : i + 2] = [(0, depth - 1)]
                break
        else:
            for i, (value, depth) in enumerate(values):
                if value >= 10:
                    values[i : i + 1] = [
                        (value // 2, depth + 1),
                        ((value + 1) // 2, depth + 1),
                    ]
                    break
            else:
                return values


def magnitude(values):
    stack = []
    for value, depth in values:
        stack.append((value, depth))
        while len(stack) >= 2 and stack[-1][1] == stack[-2][1]:
            right, depth = stack.pop()
            left, _ = stack.pop()
            stack.append((3 * left + 2 * right, depth - 1))
    if len(stack) != 1 or stack[0][1] != 0:
        raise ValueError("invalid flat snailfish tree")
    return stack[0][0]


def solve(source, part):
    numbers = [parse(line) for line in source.splitlines() if line.strip()]
    if not numbers:
        raise ValueError("no snailfish numbers")
    if part == 1:
        total = numbers[0]
        for number in numbers[1:]:
            total = add(total, number)
        return magnitude(total)
    if len(numbers) < 2:
        raise ValueError("need two snailfish numbers")
    return max(
        magnitude(add(left, right))
        for i, left in enumerate(numbers)
        for j, right in enumerate(numbers)
        if i != j
    )
