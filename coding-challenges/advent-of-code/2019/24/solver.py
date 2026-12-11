def parse(text):
    rows = text.strip().splitlines()
    if len(rows) != 5 or any(len(r) != 5 or set(r) - {'.', '#'} for r in rows):
        raise ValueError('Expected a 5 by 5 bug grid')
    return sum(1 << (5 * y + x) for y, row in enumerate(rows) for x, c in enumerate(row) if c == '#')


def neighbours(i, recursive):
    x, y = i % 5, i // 5
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        nx, ny = x + dx, y + dy
        if recursive and (nx, ny) == (2, 2):
            for k in range(5):
                yield 1, (k * 5 if dx == 1 else k * 5 + 4 if dx == -1 else k if dy == 1 else 20 + k)
        elif recursive and not (0 <= nx < 5 and 0 <= ny < 5):
            yield -1, 11 if nx < 0 else 13 if nx > 4 else 7 if ny < 0 else 17
        elif 0 <= nx < 5 and 0 <= ny < 5:
            yield 0, ny * 5 + nx


def step(levels, recursive):
    result = {}
    for level in range(min(levels, default=0) - int(recursive), max(levels, default=0) + int(recursive) + 1):
        old, mask = levels.get(level, 0), 0
        for i in range(25):
            if recursive and i == 12:
                continue
            count = sum((levels.get(level + d, 0) >> j) & 1 for d, j in neighbours(i, recursive))
            if count == 1 or count == 2 and not (old >> i) & 1:
                mask |= 1 << i
        if mask:
            result[level] = mask
    return result


def solve(text, recursive=False, minutes=200):
    mask = parse(text)
    if recursive:
        levels = {0: mask & ~(1 << 12)}
        for _ in range(minutes):
            levels = step(levels, True)
        return sum(m.bit_count() for m in levels.values())
    seen = set()
    while mask not in seen:
        seen.add(mask)
        mask = step({0: mask}, False).get(0, 0)
    return mask


def checks():
    sample = '....#\n#..#.\n#..##\n..#..\n#....'
    assert solve(sample) == 2129920
    assert solve(sample, True, 10) == 99
    assert solve('.....\n.....\n..#..\n.....\n.....', True, 0) == 0


def answer(text, part2):
    return solve(text, part2)
