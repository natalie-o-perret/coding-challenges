import json
from pathlib import Path


def reject_number(text):
    raise ValueError(f"Expected a JSON integer, got {text}")


def total(value):
    if type(value) is int:
        return value
    if isinstance(value, list):
        return sum(map(total, value))
    if isinstance(value, dict):
        return 0 if "red" in value.values() else sum(map(total, value.values()))
    return 0


def solve(source):
    return total(
        json.loads(source, parse_float=reject_number, parse_constant=reject_number)
    )


assert solve('{"a":[1,{"b":"red","c":2},3],"d":4}') == 8
assert solve('[-1,{"2":"3","x":4},true,null]') == 3
assert solve('["red",1,5]') == 6
assert solve('{"red":5,"a":"6"}') == 5
assert solve('{"x":"r\\u0065d","n":9}') == 0
assert solve('{"a":{"x":"red","n":2},"n":3}') == 3
assert solve("-7") == -7
assert solve("[]") == 0
try:
    solve("[1.5]")
    raise AssertionError("Fractional numbers must be rejected")
except ValueError:
    pass

print(f"Python: {solve(Path('../input.txt').read_text())}")
