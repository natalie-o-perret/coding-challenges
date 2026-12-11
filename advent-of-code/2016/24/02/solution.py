from collections import deque
from pathlib import Path


def shortest_route(text, return_home=False):
    grid = text.strip("\r\n").splitlines()
    if not grid or not grid[0] or any(len(row) != len(grid[0]) for row in grid):
        raise ValueError("Expected a rectangular maze")
    points = {}
    for y, row in enumerate(grid):
        for x, cell in enumerate(row):
            if cell in "0123456789":
                if cell in points:
                    raise ValueError("Duplicate numbered location")
                points[cell] = (x, y)
            elif cell not in "#.":
                raise ValueError("Invalid maze cell")
    if "0" not in points:
        raise ValueError("Missing start")
    locations = [points[key] for key in sorted(points)]
    distances = []
    for start in locations:
        visited = {start: 0}
        queue = deque([start])
        while queue:
            x, y = queue.popleft()
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if (
                    0 <= ny < len(grid)
                    and 0 <= nx < len(grid[0])
                    and grid[ny][nx] != "#"
                    and (nx, ny) not in visited
                ):
                    visited[nx, ny] = visited[x, y] + 1
                    queue.append((nx, ny))
        if any(point not in visited for point in locations):
            raise ValueError("Unreachable numbered location")
        distances.append([visited[point] for point in locations])
    n = len(locations)
    dp = {(1, 0): 0}
    for mask in range(1, 1 << n):
        for last in range(n):
            if (mask, last) not in dp:
                continue
            for target in range(n):
                if mask & (1 << target) == 0:
                    key = mask | (1 << target), target
                    value = dp[mask, last] + distances[last][target]
                    dp[key] = min(dp.get(key, value), value)
    return min(
        dp[(1 << n) - 1, last] + (distances[last][0] if return_home else 0)
        for last in range(n)
        if ((1 << n) - 1, last) in dp
    )


sample = "###########\n#0.1.....2#\n#.#######.#\n#4.......3#\n###########"
assert shortest_route(sample) == 14
assert shortest_route(sample, True) == 20
assert shortest_route("0.2", True) == 4
assert shortest_route("0", True) == 0
print(f"Python: {shortest_route(Path('../input.txt').read_text(), True)}")
