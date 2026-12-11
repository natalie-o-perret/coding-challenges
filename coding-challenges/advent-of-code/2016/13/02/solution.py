from collections import deque
from pathlib import Path


def solve(favourite, target, reachable):
    assert favourite >= 0
    queue = deque([(1, 1, 0)])
    seen = {(1, 1)}
    while queue:
        x, y, distance = queue.popleft()
        if not reachable and (x, y) == target:
            return distance
        if reachable and distance == 50:
            continue
        for nx, ny in [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]:
            if nx < 0 or ny < 0 or (nx, ny) in seen:
                continue
            n = nx * nx + 3 * nx + 2 * nx * ny + ny + ny * ny + favourite
            if n.bit_count() % 2 == 0:
                seen.add((nx, ny))
                queue.append((nx, ny, distance + 1))
    if reachable:
        return len(seen)
    raise ValueError("Unreachable target")


assert solve(10, (7, 4), False) == 11
assert solve(10, (7, 4), True) == 151
print(
    "Python:",
    solve(int(Path("../input.txt").read_text()), (31, 39), Path.cwd().name == "02"),
)
