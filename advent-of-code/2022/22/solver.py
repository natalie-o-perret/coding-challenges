import re
from collections import deque
from math import isqrt


def neg(v):
    return tuple(-x for x in v)


def fold(orientation, direction):
    u, v, n = orientation
    return [(neg(n), v, u), (u, neg(n), v), (n, v, neg(u)), (u, n, neg(v))][direction]


def solve(source, part):
    drawing, route = source.rstrip().split("\n\n")
    board = {
        (x, y): c
        for y, row in enumerate(drawing.splitlines())
        for x, c in enumerate(row)
        if c != " "
    }
    assert board and set(board.values()) <= {".", "#"}
    x_offset = min(x for x, _ in board)
    board = {(x - x_offset, y): c for (x, y), c in board.items()}
    x, y = min(x for x, y in board if y == 0 and board[x, y] == "."), 0
    direction = 0
    steps = [(1, 0), (0, 1), (-1, 0), (0, -1)]
    orientations = {}
    if part == 2:
        side = isqrt(len(board) // 6)
        assert side > 0 and side * side * 6 == len(board)
        faces = {(x // side, y // side) for x, y in board}
        assert len(faces) == 6
        start = x // side, y // side
        orientations[start] = ((1, 0, 0), (0, 1, 0), (0, 0, 1))
        queue = deque([start])
        while queue:
            face = queue.popleft()
            for d, (dx, dy) in enumerate(steps):
                other = face[0] + dx, face[1] + dy
                if other in faces:
                    expected = fold(orientations[face], d)
                    if other not in orientations:
                        orientations[other] = expected
                        queue.append(other)
                    else:
                        assert orientations[other] == expected
        normals = {o[2]: f for f, o in orientations.items()}
        assert len(normals) == 6
    tokens = re.findall(r"\d+|[LR]", route)
    assert "".join(tokens) == route
    for token in tokens:
        if token in ("L", "R"):
            direction = (direction + (1 if token == "R" else -1)) % 4
            continue
        for _ in range(int(token)):
            dx, dy = steps[direction]
            a, b, facing = x + dx, y + dy, direction
            if (a, b) not in board:
                if part == 1:
                    if dx:
                        a = (min if dx > 0 else max)(a for a, b in board if b == y)
                        b = y
                    else:
                        a = x
                        b = (min if dy > 0 else max)(b for a, b in board if a == x)
                else:
                    face = x // side, y // side
                    u, v, n = orientations[face]
                    target = normals[[u, v, neg(u), neg(v)][direction]]
                    tu, tv, _ = orientations[target]
                    facing = [tu, tv, neg(tu), neg(tv)].index(neg(n))
                    offset = y % side if direction % 2 == 0 else x % side
                    axis = v if direction % 2 == 0 else u
                    target_axis = tv if facing % 2 == 0 else tu
                    assert axis == target_axis or axis == neg(target_axis)
                    if axis != target_axis:
                        offset = side - 1 - offset
                    lx, ly = [
                        (0, offset),
                        (offset, 0),
                        (side - 1, offset),
                        (offset, side - 1),
                    ][facing]
                    a, b = target[0] * side + lx, target[1] * side + ly
            if board[a, b] == "#":
                break
            x, y, direction = a, b, facing
    return 1000 * (y + 1) + 4 * (x + x_offset + 1) + direction
