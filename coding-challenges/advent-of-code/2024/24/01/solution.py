import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from solver import evaluate, parse, self_test


def solve(source):
    return evaluate(*parse(source))


self_test()
assert solve("x00: 1\ny00: 1\n\nx00 XOR y00 -> z00\nx00 AND y00 -> z01") == 2
print(f"Python: {solve(Path('../input.txt').read_text())}")
