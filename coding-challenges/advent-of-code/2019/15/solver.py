import sys
from collections import deque

sys.path.insert(0, "../..")
import intcode

DIRECTIONS = [(0, -1), (0, 1), (-1, 0), (1, 0)]


def move(vm, command):
    vm = vm.copy()
    vm.inputs.append(command)
    state, status = vm.run()
    if state != "output" or status not in (0, 1, 2):
        raise ValueError("Invalid droid response")
    if vm.run()[0] != "blocked":
        raise ValueError("Droid did not wait for command")
    return vm, status


def explore(program):
    tiles, queue, oxygen, distance = (
        {(0, 0): 1},
        deque([((0, 0), intcode.VM(program), 0)]),
        None,
        None,
    )
    while queue:
        (x, y), vm, steps = queue.popleft()
        for command, (dx, dy) in enumerate(DIRECTIONS, 1):
            p = x + dx, y + dy
            if p in tiles:
                continue
            following, status = move(vm, command)
            tiles[p] = status
            if status:
                queue.append((p, following, steps + 1))
            if status == 2:
                if oxygen is not None:
                    raise ValueError("Multiple oxygen systems")
                oxygen, distance = p, steps + 1
    if oxygen is None:
        raise ValueError("No oxygen system")
    return tiles, oxygen, distance


def fill(tiles, oxygen):
    queue, seen, longest = deque([(oxygen, 0)]), {oxygen}, 0
    while queue:
        (x, y), steps = queue.popleft()
        longest = max(longest, steps)
        for dx, dy in DIRECTIONS:
            p = x + dx, y + dy
            if tiles.get(p, 0) and p not in seen:
                seen.add(p)
                queue.append((p, steps + 1))
    return longest


def solve(text, part):
    tiles, oxygen, distance = explore(intcode.parse(text))
    return distance if part == 1 else fill(tiles, oxygen)


def self_test():
    program = [
        3,
        200,
        1008,
        201,
        0,
        202,
        1005,
        202,
        21,
        1008,
        200,
        2,
        202,
        1005,
        202,
        42,
        104,
        0,
        1105,
        1,
        0,
        1008,
        200,
        1,
        202,
        1005,
        202,
        33,
        104,
        0,
        1105,
        1,
        0,
        1101,
        1,
        0,
        201,
        104,
        2,
        1105,
        1,
        0,
        1101,
        0,
        0,
        201,
        104,
        1,
        1105,
        1,
        0,
    ]
    tiles, oxygen, distance = explore(program)
    assert distance == 1 and oxygen == (0, -1) and len(tiles) == 8
    assert fill(tiles, oxygen) == 1
    assert fill({(0, 0): 2, (1, 0): 1, (2, 0): 1, (1, 1): 1}, (0, 0)) == 2
