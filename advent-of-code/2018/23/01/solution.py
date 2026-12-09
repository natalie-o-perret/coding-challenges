import re
from pathlib import Path


def solve(source):
    bots = []
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(r"pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)", line.strip())
        if not match:
            raise ValueError("Invalid bot")
        bots.append(tuple(map(int, match.groups())))
    if not bots:
        raise ValueError("No bots")
    x, y, z, r = max(bots, key=lambda b: b[3])
    return sum(abs(x - a) + abs(y - b) + abs(z - c) <= r for a, b, c, _ in bots)


if __name__ == "__main__":
    assert solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") == 2
    assert solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") == 1
    assert solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") == 2
    print(f"Python: {solve(Path('../input.txt').read_text())}")
