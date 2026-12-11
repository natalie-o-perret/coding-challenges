import heapq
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
    low = [min(b[k] - b[3] for b in bots) for k in range(3)]
    size = 1
    while size <= max(max(b[k] + b[3] for b in bots) - low[k] for k in range(3)):
        size *= 2

    def distance(point, corner, size):
        return sum(max(c - p, 0, p - (c + size - 1)) for p, c in zip(point, corner))

    def cube(corner, size):
        count = sum(distance(b[:3], corner, size) <= b[3] for b in bots)
        return (-count, distance((0, 0, 0), corner, size), size, corner)

    queue = [cube(tuple(low), size)]
    while queue:
        _, distance_to_origin, size, corner = heapq.heappop(queue)
        if size == 1:
            return distance_to_origin
        size //= 2
        for x in (0, size):
            for y in (0, size):
                for z in (0, size):
                    heapq.heappush(
                        queue,
                        cube(tuple(c + d for c, d in zip(corner, (x, y, z))), size),
                    )


if __name__ == "__main__":
    assert solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") == 2
    assert solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") == 14
    assert solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") == 10
    print(f"Python: {solve(Path('../input.txt').read_text())}")
