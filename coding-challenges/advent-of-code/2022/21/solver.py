from fractions import Fraction
from functools import cache
from operator import add, mul, sub, truediv

OPERATIONS = {"+": add, "-": sub, "*": mul, "/": truediv}


def solve(source, part):
    expressions = {}
    for line in source.splitlines():
        name, expression = line.split(": ")
        words = expression.split()
        assert len(words) == 1 or len(words) == 3 and words[1] in "+-*/"
        expressions[name] = words

    def value(name, human=None):
        if name == "humn" and human is not None:
            return human
        words = expressions[name]
        if len(words) == 1:
            return Fraction(words[0])
        a, b = value(words[0], human), value(words[2], human)
        return OPERATIONS[words[1]](a, b)

    @cache
    def depends(name):
        words = expressions[name]
        return (
            name == "humn"
            or len(words) == 3
            and (depends(words[0]) or depends(words[2]))
        )

    if part == 1:
        answer = value("root")
    else:
        a, _, b = expressions["root"]
        assert depends(a) != depends(b), "root needs exactly one unknown branch"
        node, target = (a, value(b)) if depends(a) else (b, value(a))
        while node != "humn":
            left, op, right = expressions[node]
            assert depends(left) != depends(right), "non-invertible expression"
            if depends(left):
                known = value(right)
                target = {"+": sub, "-": add, "*": truediv, "/": mul}[op](target, known)
                node = left
            else:
                known = value(left)
                target = (
                    OPERATIONS[op](known, target)
                    if op in "-/"
                    else {"+": sub, "*": truediv}[op](target, known)
                )
                node = right
        answer = target
        assert value(a, answer) == value(b, answer), "invalid candidate"
    assert answer.denominator == 1
    return answer.numerator
