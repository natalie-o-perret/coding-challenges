from collections import Counter


def solve(source, part):
    elves = {
        (x, y)
        for y, row in enumerate(source.splitlines())
        for x, c in enumerate(row)
        if c == "#"
    }
    assert elves
    directions = [(0, -1), (0, 1), (-1, 0), (1, 0)]
    round_number = 0
    while True:
        proposals = {}
        for x, y in elves:
            if all(
                (x + dx, y + dy) not in elves
                for dx in (-1, 0, 1)
                for dy in (-1, 0, 1)
                if dx or dy
            ):
                continue
            for i in range(4):
                dx, dy = directions[(round_number + i) % 4]
                checks = (
                    [(x + dx, y + d) for d in (-1, 0, 1)]
                    if dx
                    else [(x + d, y + dy) for d in (-1, 0, 1)]
                )
                if all(p not in elves for p in checks):
                    proposals[x, y] = x + dx, y + dy
                    break
        counts = Counter(proposals.values())
        moved = False
        for old, new in proposals.items():
            if counts[new] == 1:
                elves.remove(old)
                elves.add(new)
                moved = True
        round_number += 1
        if part == 2 and not moved:
            return round_number
        if part == 1 and round_number == 10:
            return (max(x for x, _ in elves) - min(x for x, _ in elves) + 1) * (
                max(y for _, y in elves) - min(y for _, y in elves) + 1
            ) - len(elves)
