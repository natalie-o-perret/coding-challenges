import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from intcode import execute, parse


def solve(text, part):
    outputs = execute(parse(text), [part])
    if not outputs:
        raise ValueError("no BOOST output")
    return outputs[-1]


def check():
    quine = [109, 1, 204, -1, 1001, 100, 1, 100, 1008, 100, 16, 101, 1006, 101, 0, 99]
    assert execute(quine, []) == quine
    assert execute([1102, 34915192, 34915192, 7, 4, 7, 99, 0], []) == [1219070632396864]
    assert solve("109,1,203,2,204,2,99", 2) == 2
    return True
