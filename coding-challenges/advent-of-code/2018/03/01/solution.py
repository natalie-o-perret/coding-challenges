import re


def solve(source):
    claims = []
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(r"\s*#(\d+) @ (\d+),(\d+): (\d+)x(\d+)\s*", line)
        if match is None:
            raise ValueError("invalid claim")
        identifier, x, y, width, height = map(int, match.groups())
        if width == 0 or height == 0 or any(c[0] == identifier for c in claims):
            raise ValueError("empty or duplicate claim")
        claims.append((identifier, x, y, x + width, y + height))
    xs = sorted({v for _, x, _, right, _ in claims for v in (x, right)})
    ys = sorted({v for _, _, y, _, bottom in claims for v in (y, bottom)})
    xi, yi = {x: i for i, x in enumerate(xs)}, {y: i for i, y in enumerate(ys)}
    grid = [[0] * len(ys) for _ in xs]
    for _, x, y, right, bottom in claims:
        a, b, c, d = xi[x], yi[y], xi[right], yi[bottom]
        grid[a][b] += 1
        grid[c][b] -= 1
        grid[a][d] -= 1
        grid[c][d] += 1
    area = 0
    for x in range(len(xs)):
        for y in range(len(ys)):
            grid[x][y] += (
                (grid[x - 1][y] if x else 0)
                + (grid[x][y - 1] if y else 0)
                - (grid[x - 1][y - 1] if x and y else 0)
            )
            if x + 1 < len(xs) and y + 1 < len(ys) and grid[x][y] > 1:
                area += (xs[x + 1] - xs[x]) * (ys[y + 1] - ys[y])
    return area


if __name__ == "__main__":
    assert solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2") == 4
    assert solve("#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2") == 0
    assert solve("#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2") == 2000000000
    print(f"Python: {solve(open('../input.txt').read())}")
