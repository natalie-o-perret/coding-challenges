def solve(source, part):
    total = 0
    for line in source.splitlines():
        a, b = line.split()
        opponent, code = ord(a) - ord("A"), ord(b) - ord("X")
        assert 0 <= opponent < 3 and 0 <= code < 3
        move = code if part == 1 else (opponent + code - 1) % 3
        total += (
            move
            + 1
            + (3 if move == opponent else 6 if (move - opponent) % 3 == 1 else 0)
        )
    return total
