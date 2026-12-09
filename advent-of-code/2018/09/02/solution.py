import re


def high_score(players, last):
    assert players > 0 and last >= 0
    before = [0] * (last + 1)
    after = [0] * (last + 1)
    scores = [0] * players
    current = 0
    for marble in range(1, last + 1):
        if marble % 23:
            left = after[current]
            right = after[left]
            before[marble], after[marble] = left, right
            after[left] = before[right] = marble
            current = marble
        else:
            for _ in range(7):
                current = before[current]
            scores[(marble - 1) % players] += marble + current
            after[before[current]] = after[current]
            before[after[current]] = before[current]
            current = after[current]
    return max(scores)


def solve(source):
    match = re.fullmatch(
        r"\s*(\d+) players; last marble is worth (\d+) points\s*", source
    )
    if not match:
        raise ValueError("Invalid marble game")
    players, last = map(int, match.groups())
    if players <= 0:
        raise ValueError("Players must be positive")
    return high_score(players, last * 100)


if __name__ == "__main__":
    assert high_score(9, 25) == 32
    assert high_score(10, 1618) == 8317
    assert high_score(13, 7999) == 146373
    assert high_score(1, 0) == 0
    assert solve("9 players; last marble is worth 25 points") == 22563
    with open("../input.txt") as source:
        print(f"Python: {solve(source.read())}")
