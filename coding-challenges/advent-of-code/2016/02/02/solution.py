from pathlib import Path
import re


def solve(source, part):
    board = (
        ["123", "456", "789"]
        if part == 1
        else ["  1  ", " 234 ", "56789", " ABC ", "  D  "]
    )
    x, y = (1, 1) if part == 1 else (0, 2)
    code = ""
    for line in source.strip().splitlines():
        for c in line:
            if c not in "UDLR":
                raise ValueError("invalid direction")
            dx, dy = {"U": (0, -1), "D": (0, 1), "L": (-1, 0), "R": (1, 0)}[c]
            a, b = x + dx, y + dy
            if 0 <= b < len(board) and 0 <= a < len(board[b]) and board[b][a] != " ":
                x, y = a, b
        code += board[y][x]
    return code


assert solve("ULL\nRRDDD\nLURDL\nUUUUD", 2) == "5DB3"
print("Python: " + solve(Path("../input.txt").read_text(), 2))
