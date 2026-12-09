def solve(source, minutes):
    if minutes < 0:
        raise ValueError('Negative minute count')
    rows = source.strip().splitlines()
    if not rows or not rows[0] or any(len(r) != len(rows[0]) or set(r) - set('.|#') for r in rows):
        raise ValueError('Invalid grid')
    width, height = len(rows[0]), len(rows)
    state = ''.join(rows)
    seen = {}
    minute = 0
    while minute < minutes:
        if state in seen:
            period = minute - seen[state]
            skip = (minutes - minute) // period
            if skip:
                minute += skip * period
                continue
        seen[state] = minute
        result = []
        for y in range(height):
            for x in range(width):
                neighbours = [state[ny * width + nx] for ny in range(max(0, y-1), min(height, y+2)) for nx in range(max(0, x-1), min(width, x+2)) if (nx, ny) != (x, y)]
                c = state[y * width + x]
                result.append('|' if c == '.' and neighbours.count('|') >= 3 else '#' if c == '|' and neighbours.count('#') >= 3 else '.' if c == '#' and not ('#' in neighbours and '|' in neighbours) else c)
        state = ''.join(result)
        minute += 1
    return state.count('|') * state.count('#')


def check():
    cycle = '#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||'
    assert solve(cycle, 10) == 160
    assert solve(cycle, 1_000_000_000) == 360
    assert solve('.#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|.', 10) == 1147
    assert solve('.|\n#.', 1_000_000_000) == 0
