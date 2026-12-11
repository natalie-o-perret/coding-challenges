from collections import deque
from pathlib import Path
import re


def parse(source):
    nodes = {}
    for line in source.splitlines():
        if not line.startswith("/dev/grid/"):
            if line.strip() and not line.startswith(("root@", "Filesystem")):
                raise ValueError("Invalid node header")
            continue
        m = re.fullmatch(
            r"/dev/grid/node-x(\d+)-y(\d+)\s+(\d+)T\s+(\d+)T\s+(\d+)T\s+(\d+)%\s*", line
        )
        if not m:
            raise ValueError("Invalid node")
        x, y, size, used, avail, percent = map(int, m.groups())
        if (
            (x, y) in nodes
            or size <= 0
            or used > size
            or avail != size - used
            or percent > 100
        ):
            raise ValueError("Invalid node capacity")
        nodes[x, y] = (size, used)
    if not nodes or (0, 0) not in nodes:
        raise ValueError("Missing origin")
    return nodes


def solve(source, transfer=False):
    nodes = parse(source)
    positions = sorted(nodes)
    sizes, initial = zip(*(nodes[p] for p in positions))
    if not transfer:
        return sum(
            a != b and u > 0 and u <= sizes[b] - initial[b]
            for a, u in enumerate(initial)
            for b in range(len(sizes))
        )
    target = positions.index((0, 0))
    goal = positions.index(max((p for p in positions if p[1] == 0)))
    if initial[goal] == 0:
        raise ValueError("Goal node has no data")
    by_position = {p: i for i, p in enumerate(positions)}
    adjacent = [
        [
            by_position[q]
            for q in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
            if q in by_position
        ]
        for x, y in positions
    ]
    floor = min(sizes)
    movable = {i for i, u in enumerate(initial) if u <= floor}
    walls = set(range(len(sizes))) - movable
    positive = sorted(initial[i] for i in movable if initial[i])
    empty = [i for i in movable if not initial[i]]
    # The reduced state is exact only when every legal move swaps one payload with the unique hole.
    fast = (
        len(empty) == 1
        and goal in movable
        and target in movable
        and bool(positive)
        and max(initial[i] for i in movable) <= min(sizes[i] for i in movable)
        and (
            len(positive) < 2
            or positive[0] + positive[1] > max(sizes[i] for i in movable)
        )
        and all(
            initial[w] > max(sizes[i] for i in movable)
            and sizes[w] - initial[w] < positive[0]
            for w in walls
        )
        and all(
            initial[w] > sizes[v] - initial[v]
            for w in walls
            for v in adjacent[w]
            if v in walls
        )
    )
    start = (empty[0], goal) if fast else (initial, goal)
    queue, seen = deque([(start, 0)]), {start}
    while queue:
        state, distance = queue.popleft()
        payload, g = state
        if g == target:
            return distance
        successors = []
        if fast:
            for a in adjacent[payload]:
                if a in movable:
                    successors.append((a, payload if a == g else g))
        else:
            for a, used in enumerate(payload):
                if not used:
                    continue
                for b in adjacent[a]:
                    if used <= sizes[b] - payload[b]:
                        moved = list(payload)
                        moved[b] += used
                        moved[a] = 0
                        successors.append((tuple(moved), b if a == g else g))
        for successor in successors:
            if successor not in seen:
                seen.add(successor)
                queue.append((successor, distance + 1))
    raise ValueError("Goal data cannot reach origin")


SAMPLE = "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%"
assert solve(SAMPLE) == 1
assert solve(SAMPLE, True) == 1
assert (
    solve(
        "/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%", True
    )
    == 1
)
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text(), True)}")
