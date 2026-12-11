from collections import deque


def game(left, right, recursive):
    left, right = deque(left), deque(right)
    seen = set()
    while left and right:
        state = (tuple(left), tuple(right))
        if state in seen:
            if not recursive:
                raise ValueError("Non-terminating ordinary combat")
            return 1, left
        seen.add(state)
        a, b = left.popleft(), right.popleft()
        if recursive and len(left) >= a and len(right) >= b:
            winner, _ = game(list(left)[:a], list(right)[:b], True)
        else:
            winner = 1 if a > b else 2
        if winner == 1:
            left.extend((a, b))
        else:
            right.extend((b, a))
    return (1, left) if left else (2, right)


def solve(source, part):
    blocks = source.replace("\r\n", "\n").strip().split("\n\n")
    if len(blocks) != 2:
        raise ValueError("Expected two players")
    decks = []
    for player, block in enumerate(blocks, 1):
        lines = block.splitlines()
        if (
            lines[0] != f"Player {player}:"
            or len(lines) < 2
            or any(not x.isascii() or not x.isdigit() or int(x) <= 0 for x in lines[1:])
        ):
            raise ValueError("Invalid deck")
        decks.append([int(x) for x in lines[1:]])
    if len(set(decks[0] + decks[1])) != sum(map(len, decks)):
        raise ValueError("Cards must be distinct")
    _, deck = game(*decks, part == 2)
    return sum(i * card for i, card in enumerate(reversed(deck), 1))


def check():
    text = "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10"
    assert solve(text, 1) == 306
    assert solve(text, 2) == 291
    assert game([43, 19], [2, 29, 14], True)[0] == 1
