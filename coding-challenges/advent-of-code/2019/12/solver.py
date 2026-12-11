import math
import re


def parse(text):
    moons = []
    for line in text.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(r"\s*<x=(-?\d+), y=(-?\d+), z=(-?\d+)>\s*", line)
        if match is None:
            raise ValueError("Invalid moon")
        moons.append(list(map(int, match.groups())))
    if not moons:
        raise ValueError("No moons")
    return moons


def step(positions, velocities):
    for a in range(len(positions)):
        for b in range(a):
            for axis in range(3):
                change = (positions[a][axis] < positions[b][axis]) - (
                    positions[a][axis] > positions[b][axis]
                )
                velocities[a][axis] += change
                velocities[b][axis] -= change
    for p, v in zip(positions, velocities):
        for axis in range(3):
            p[axis] += v[axis]


def energy(moons, steps):
    if steps < 0:
        raise ValueError("Negative steps")
    positions = [p[:] for p in moons]
    velocities = [[0] * 3 for _ in moons]
    for _ in range(steps):
        step(positions, velocities)
    return sum(
        sum(map(abs, p)) * sum(map(abs, v)) for p, v in zip(positions, velocities)
    )


def period(moons):
    result = 1
    for axis in range(3):
        start = [p[axis] for p in moons]
        positions, velocities, count = start[:], [0] * len(start), 0
        while True:
            for a in range(len(start)):
                for b in range(a):
                    change = (positions[a] < positions[b]) - (
                        positions[a] > positions[b]
                    )
                    velocities[a] += change
                    velocities[b] -= change
            positions = [p + v for p, v in zip(positions, velocities)]
            count += 1
            if positions == start and not any(velocities):
                break
        result = math.lcm(result, count)
    return result


def solve(text, part):
    moons = parse(text)
    return energy(moons, 1000) if part == 1 else period(moons)


def self_test():
    sample = parse(
        "<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>"
    )
    assert energy(sample, 10) == 179
    assert period(sample) == 2772
    assert period([[0, 0, 0]]) == 1
