def solve(source, part):
    import operator

    comparisons = {
        ">": operator.gt,
        "<": operator.lt,
        ">=": operator.ge,
        "<=": operator.le,
        "==": operator.eq,
        "!=": operator.ne,
    }
    registers = {}
    highest = 0
    for line in source.splitlines():
        name, operation, amount, keyword, condition, comparison, value = line.split()
        assert (
            keyword == "if"
            and operation in ("inc", "dec")
            and comparison in comparisons
        )
        registers.setdefault(name, 0)
        registers.setdefault(condition, 0)
        if comparisons[comparison](registers[condition], int(value)):
            registers[name] += int(amount) * (1 if operation == "inc" else -1)
            highest = max(highest, registers[name])
    return max(registers.values(), default=0) if part == 1 else highest


assert solve("a dec 1 if b == 0", 1) == 0
assert solve("a inc 5 if a == 0\na dec 10 if a == 5", 1) == -5
assert (
    solve(
        "b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10",
        1,
    )
    == 1
)
with open("../input.txt") as source:
    print(f"Python: {solve(source.read(), 1)}")
