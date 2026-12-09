from collections import deque


def parse(source):
    rows = source.strip().splitlines()
    if not rows or len(rows[0]) < 3 or len(rows) < 3:
        raise ValueError("Invalid map")
    width = len(rows[0])
    if any(len(row) != width or set(row) - set("#.EG") for row in rows):
        raise ValueError("Invalid map")
    if any(c != "#" for c in rows[0] + rows[-1]) or any(
        row[0] != "#" or row[-1] != "#" for row in rows
    ):
        raise ValueError("Map must be enclosed")
    grid = "".join(rows)
    units = [[p, c, 200] for p, c in enumerate(grid) if c in "EG"]
    if not units:
        raise ValueError("No units")
    return width, grid, units


def battle(source, power=3, protect=False):
    width, grid, units = parse(source)
    neighbours = lambda p: (p - width, p - 1, p + 1, p + width)
    rounds, seen = 0, set()
    while True:
        state = tuple((u[0], u[2]) for u in units)
        if state in seen:
            return None
        seen.add(state)
        for unit in sorted(units, key=lambda u: u[0]):
            if unit[2] <= 0:
                continue
            enemies = [u for u in units if u[2] > 0 and u[1] != unit[1]]
            if not enemies:
                return rounds * sum(max(0, u[2]) for u in units)
            occupied = {u[0] for u in units if u[2] > 0 and u is not unit}
            adjacent = [u for u in enemies if u[0] in neighbours(unit[0])]
            if not adjacent:
                targets = {
                    p
                    for u in enemies
                    for p in neighbours(u[0])
                    if grid[p] != "#" and p not in occupied
                }
                queue = deque([unit[0]])
                paths = {unit[0]: (0, unit[0])}
                while queue:
                    p = queue.popleft()
                    distance, first = paths[p]
                    for n in neighbours(p):
                        if grid[n] != "#" and n not in occupied and n not in paths:
                            paths[n] = (distance + 1, n if distance == 0 else first)
                            queue.append(n)
                reachable = targets & paths.keys()
                if reachable:
                    target = min(reachable, key=lambda p: (paths[p][0], p))
                    unit[0] = paths[target][1]
                adjacent = [u for u in enemies if u[0] in neighbours(unit[0])]
            if adjacent:
                victim = min(adjacent, key=lambda u: (u[2], u[0]))
                victim[2] -= power if unit[1] == "E" else 3
                if protect and victim[1] == "E" and victim[2] <= 0:
                    return None
        rounds += 1


def solve(source, part2=False):
    if not part2:
        result = battle(source)
        if result is None:
            raise ValueError("Stalemate")
        return result
    if not any(u[1] == "E" for u in parse(source)[2]):
        raise ValueError("No elves")
    # Above 200 every elf attack already kills in one hit.
    for power in range(3, 201):
        result = battle(source, power, True)
        if result is not None:
            return result
    raise ValueError("No casualty-free elf victory (stalemate or unavoidable death)")


def check():
    sample = "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######"
    assert solve(sample) == 27730
    assert solve(sample, True) == 4988
    assert solve("#####\n#EG.#\n#####") == 134
    assert solve("#####\n#EG.#\n#####", True) == 134
    assert battle("#####\n#E#G#\n#####") is None
