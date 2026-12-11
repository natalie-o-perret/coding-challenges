import re


def solve(source, part):
    groups = re.split(r"\n\s*\n", source.strip())
    if len(groups) < 2:
        raise ValueError("missing bingo boards")
    draws = [int(value) for value in groups[0].split(",")]
    boards = [
        [list(map(int, row.split())) for row in group.splitlines()]
        for group in groups[1:]
    ]
    if any(len(board) != 5 or any(len(row) != 5 for row in board) for board in boards):
        raise ValueError("expected 5 by 5 boards")
    marked, won = set(), set()
    last = None
    for number in draws:
        marked.add(number)
        for i, board in enumerate(boards):
            if i in won:
                continue
            if any(all(value in marked for value in row) for row in board) or any(
                all(board[y][x] in marked for y in range(5)) for x in range(5)
            ):
                won.add(i)
                last = number * sum(
                    value for row in board for value in row if value not in marked
                )
                if part == 1:
                    return last
        if len(won) == len(boards):
            return last
    raise ValueError("not all required boards won")
