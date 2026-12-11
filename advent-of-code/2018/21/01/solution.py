import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
import device


def solve(source):
    return device.solve(source, 21, 1)


if __name__ == "__main__":
    device.self_test()
    print(f"Python: {solve(Path('../input.txt').read_text())}")
