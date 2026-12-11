import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from intcode import execute, parse


def solve(text, part):
    outputs = execute(parse(text), [1 if part == 1 else 5])
    if not outputs or (part == 1 and any(outputs[:-1])):
        raise ValueError("failed diagnostic")
    return outputs[-1]


def check():
    assert solve("3,0,4,0,99", 1) == 1
    assert solve("3,0,4,0,99", 2) == 5
    assert execute([3, 9, 8, 9, 10, 9, 4, 9, 99, -1, 8], [8]) == [1]
    return True
