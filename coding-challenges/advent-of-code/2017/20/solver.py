import math
import re


def parse(source):
    pattern = r"p=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*v=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>,\s*a=<\s*(-?\d+)\s*,\s*(-?\d+)\s*,\s*(-?\d+)\s*>"
    particles = []
    for line in source.splitlines():
        match = re.fullmatch(pattern, line.strip())
        if not match:
            raise ValueError("Invalid particle")
        particles.append(tuple(map(int, match.groups())))
    if not particles:
        raise ValueError("No particles")
    return particles


def closest(source):
    def key(particle):
        coefficients = [0, 0, 0]
        for p, v, a in zip(particle[:3], particle[3:6], particle[6:]):
            sign = next((1 if n > 0 else -1 for n in (a, v, p) if n), 0)
            for i, n in enumerate((a, a + 2 * v, 2 * p)):
                coefficients[i] += sign * n
        return tuple(coefficients)

    particles = parse(source)
    return min(range(len(particles)), key=lambda i: key(particles[i]))


def roots(a, b, c):
    if a == 0:
        if b == 0:
            return None if c == 0 else set()
        return {-c // b} if -c % b == 0 and -c // b >= 0 else set()
    discriminant = b * b - 4 * a * c
    if discriminant < 0:
        return set()
    root = math.isqrt(discriminant)
    if root * root != discriminant:
        return set()
    return {
        n // (2 * a)
        for n in (-b - root, -b + root)
        if n % (2 * a) == 0 and n // (2 * a) >= 0
    }


def survivors(source):
    particles = parse(source)
    events = {}
    for i, left in enumerate(particles):
        for j in range(i):
            right = particles[j]
            times = None
            for axis in range(3):
                p, v, a = (
                    left[axis + offset] - right[axis + offset] for offset in (0, 3, 6)
                )
                axis_times = roots(a, a + 2 * v, 2 * p)
                if axis_times is not None:
                    times = axis_times if times is None else times & axis_times
            for time in {0} if times is None else times:
                events.setdefault(time, []).append((i, j))
    alive = set(range(len(particles)))
    for time in sorted(events):
        removed = {
            i for pair in events[time] if all(j in alive for j in pair) for i in pair
        }
        alive -= removed
    return len(alive)
