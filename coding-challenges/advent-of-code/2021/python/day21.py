import re
from functools import cache


def solve(source, part):
    lines = source.strip().splitlines()
    if len(lines) != 2:
        raise ValueError("expected two players")
    positions = []
    for player, line in enumerate(lines, 1):
        match = re.fullmatch(rf"Player {player} starting position: (\d+)", line.strip())
        if not match or not 1 <= int(match[1]) <= 10:
            raise ValueError("invalid player position")
        positions.append(int(match[1]))
    if part == 1:
        scores, rolls, die, turn = [0, 0], 0, 1, 0
        while max(scores) < 1000:
            move = 0
            for _ in range(3):
                move += die
                die = die % 100 + 1
            rolls += 3
            positions[turn] = (positions[turn] + move - 1) % 10 + 1
            scores[turn] += positions[turn]
            turn = 1 - turn
        return min(scores) * rolls

    @cache
    def universes(p1, p2, s1, s2):
        if s2 >= 21:
            return 0, 1
        first = second = 0
        for move, count in ((3, 1), (4, 3), (5, 6), (6, 7), (7, 6), (8, 3), (9, 1)):
            position = (p1 + move - 1) % 10 + 1
            other, current = universes(p2, position, s2, s1 + position)
            first += count * current
            second += count * other
        return first, second

    return max(universes(*positions, 0, 0))
