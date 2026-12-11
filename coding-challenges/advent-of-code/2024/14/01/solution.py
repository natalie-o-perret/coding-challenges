from math import lcm, prod
from pathlib import Path
import re


def solve(source, tree=False, width=101, height=103):
    robots = []
    for line in source.splitlines():
        match = re.fullmatch(r"p=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)", line)
        if not match:
            raise ValueError("Invalid robot")
        robots.append(tuple(map(int, match.groups())))
    if not robots:
        raise ValueError("Expected robots")
    if tree:
        # A tree forms a connected picture, background robots need not shrink its bounding box.
        def alignment(t):
            occupied = {((x + t * vx) % width, (y + t * vy) % height) for x, y, vx, vy in robots}
            adjacent = sum((x + dx, y + dy) in occupied for x, y in occupied for dx, dy in [(1, 0), (0, 1)])
            return adjacent - 4 * (len(robots) - len(occupied)), len(occupied)
        return max(range(lcm(width, height)), key=alignment)
    quadrants = [0] * 4
    for x, y, vx, vy in robots:
        x, y = (x + 100 * vx) % width, (y + 100 * vy) % height
        if x != width // 2 and y != height // 2:
            quadrants[(x > width // 2) + 2 * (y > height // 2)] += 1
    return prod(quadrants)


assert solve("p=0,0 v=0,0\np=10,0 v=0,0\np=0,6 v=0,0\np=10,6 v=0,0", width=11, height=7) == 1
assert solve("p=0,0 v=1,0\np=15,0 v=-1,0", True) == 7
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
