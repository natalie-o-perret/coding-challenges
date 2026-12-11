import re
from collections import Counter
from math import prod


def intersection(left, right):
    bounds = tuple(
        (max(left[i][0], right[i][0]), min(left[i][1], right[i][1])) for i in range(3)
    )
    return bounds if all(low <= high for low, high in bounds) else None


def solve(source, part):
    cubes = Counter()
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(
            r"(on|off) x=(-?\d+)\.\.(-?\d+),y=(-?\d+)\.\.(-?\d+),z=(-?\d+)\.\.(-?\d+)",
            line.strip(),
        )
        if not match:
            raise ValueError("invalid reboot instruction")
        values = list(map(int, match.groups()[1:]))
        box = tuple(zip(values[::2], values[1::2]))
        if any(low > high for low, high in box):
            raise ValueError("reversed cuboid bounds")
        if part == 1:
            box = intersection(box, ((-50, 50),) * 3)
            if box is None:
                continue
        updates = Counter()
        for previous, sign in cubes.items():
            overlap = intersection(previous, box)
            if overlap is not None:
                updates[overlap] -= sign
        if match[1] == "on":
            updates[box] += 1
        for cuboid, sign in updates.items():
            cubes[cuboid] += sign
            if cubes[cuboid] == 0:
                del cubes[cuboid]
    return sum(
        sign * prod(high - low + 1 for low, high in box) for box, sign in cubes.items()
    )
