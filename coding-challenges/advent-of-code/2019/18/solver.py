from collections import deque
from functools import lru_cache
from heapq import heappop, heappush
from string import ascii_letters


def answer(text, part2):
    rows = text.strip().splitlines()
    if not rows or not rows[0] or any(len(r) != len(rows[0]) or set(r) - set('#.@' + ascii_letters) for r in rows):
        raise ValueError('Invalid key maze')
    width, height = len(rows[0]), len(rows)
    grid = list(''.join(rows))
    starts = [i for i, c in enumerate(grid) if c == '@']
    if part2 and len(starts) == 1:
        p = starts[0]
        x, y = p % width, p // width
        if not (0 < x < width - 1 and 0 < y < height - 1) or any(grid[p + dy * width + dx] not in '.@' for dy in (-1, 0, 1) for dx in (-1, 0, 1)):
            raise ValueError('Cannot split entrance')
        for d in (0, 1, -1, width, -width):
            grid[p + d] = '#'
        starts = [p + dy * width + dx for dy in (-1, 1) for dx in (-1, 1)]
    if len(starts) != (4 if part2 else 1):
        raise ValueError('Wrong number of entrances')
    keys = [c for c in grid if 'a' <= c <= 'z']
    if len(keys) != len(set(keys)):
        raise ValueError('Duplicate key')
    goal = sum(1 << (ord(c) - 97) for c in keys)

    @lru_cache(None)
    def reachable(start, held):
        queue, seen, found = deque([(start, 0)]), {start}, []
        while queue:
            p, distance = queue.popleft()
            x, y = p % width, p // width
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                q = ny * width + nx
                if not (0 <= nx < width and 0 <= ny < height) or q in seen:
                    continue
                c = grid[q]
                if c == '#' or 'A' <= c <= 'Z' and not held & (1 << (ord(c) - 65)):
                    continue
                seen.add(q)
                key = 1 << (ord(c) - 97) if 'a' <= c <= 'z' else 0
                if key and not held & key:
                    found.append((q, key, distance + 1))
                else:
                    queue.append((q, distance + 1))
        return found

    start = (tuple(starts), 0)
    best, queue = {start: 0}, [(0, *start)]
    while queue:
        distance, positions, held = heappop(queue)
        if best[(positions, held)] != distance:
            continue
        if held == goal:
            return distance
        for robot, position in enumerate(positions):
            for p, key, steps in reachable(position, held):
                updated = positions[:robot] + (p,) + positions[robot + 1:]
                state = (updated, held | key)
                cost = distance + steps
                if cost < best.get(state, float('inf')):
                    best[state] = cost
                    heappush(queue, (cost, *state))
    raise ValueError('Unreachable keys')


def checks():
    assert answer('#########\n#b.A.@.a#\n#########', False) == 8
    assert answer('#######\n#@.a.b#\n#######', False) == 4
    assert answer('#######\n#a.#Cd#\n##...##\n##.@.##\n##...##\n#cB#Ab#\n#######', True) == 8
    assert answer('###############\n#d.ABC.#.....a#\n######@#@######\n###############\n######@#@######\n#b.....#.....c#\n###############', True) == 24
