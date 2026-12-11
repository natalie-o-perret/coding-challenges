def solve(source, part):
    rope = [(0, 0)] * (2 if part == 1 else 10)
    visited = {rope[-1]}
    for line in source.splitlines():
        direction, count = line.split()
        dx, dy = {"R": (1, 0), "L": (-1, 0), "U": (0, 1), "D": (0, -1)}[direction]
        for _ in range(int(count)):
            rope[0] = rope[0][0] + dx, rope[0][1] + dy
            for i in range(1, len(rope)):
                x, y = rope[i]
                a, b = rope[i - 1][0] - x, rope[i - 1][1] - y
                if max(abs(a), abs(b)) > 1:
                    rope[i] = x + (a > 0) - (a < 0), y + (b > 0) - (b < 0)
            visited.add(rope[-1])
    return len(visited)
