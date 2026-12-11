def infect(source, bursts, evolved):
    rows = source.splitlines()
    if (
        not rows
        or len(rows) % 2 == 0
        or any(len(row) != len(rows) or set(row) - {".", "#"} for row in rows)
    ):
        raise ValueError("Expected an odd square grid")
    center = len(rows) // 2
    nodes = {
        (x - center, y - center): 2
        for y, row in enumerate(rows)
        for x, cell in enumerate(row)
        if cell == "#"
    }
    x = y = direction = answer = 0
    moves = ((0, -1), (1, 0), (0, 1), (-1, 0))
    for _ in range(bursts):
        key = x, y
        state = nodes.get(key, 0)
        direction = (
            direction + (state - 1 if evolved else (1 if state == 2 else -1))
        ) % 4
        state = (state + (1 if evolved else 2)) % 4
        if state:
            nodes[key] = state
        else:
            nodes.pop(key, None)
        answer += state == 2
        dx, dy = moves[direction]
        x, y = x + dx, y + dy
    return answer
