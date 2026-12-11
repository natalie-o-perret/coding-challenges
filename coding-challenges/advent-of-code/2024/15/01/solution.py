from pathlib import Path


def solve(source, wide=False):
    grid, moves = source.replace("\r\n", "\n").strip().split("\n\n", 1)
    rows = grid.splitlines()
    if not rows or not rows[0] or any(len(row) != len(rows[0]) or any(c not in "#.@O" for c in row) for row in rows):
        raise ValueError("Invalid warehouse")
    if rows[0] != "#" * len(rows[0]) or rows[-1] != rows[0] or any(row[0] != "#" or row[-1] != "#" for row in rows):
        raise ValueError("Warehouse must be enclosed")
    walls, boxes, players = set(), set(), []
    scale = 2 if wide else 1
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            p = x * scale, y
            if c == "#":
                walls.update((p[0] + i, y) for i in range(scale))
            elif c == "O":
                boxes.add(p)
            elif c == "@":
                players.append(p)
    if len(players) != 1:
        raise ValueError("Expected one robot")
    player = players[0]
    for move in "".join(moves.split()):
        if move not in "<>^v":
            raise ValueError("Invalid move")
        dx, dy = {"<": (-1, 0), ">": (1, 0), "^": (0, -1), "v": (0, 1)}[move]
        target = player[0] + dx, player[1] + dy
        todo, moving, blocked = [target], set(), False
        while todo:
            p = todo.pop()
            if p in walls:
                blocked = True
                break
            box = p if p in boxes else (p[0] - 1, p[1]) if wide and (p[0] - 1, p[1]) in boxes else None
            if box is None or box in moving:
                continue
            moving.add(box)
            for i in range(scale):
                dest = box[0] + i + dx, box[1] + dy
                if not (dest[1] == box[1] and box[0] <= dest[0] < box[0] + scale):
                    todo.append(dest)
        if not blocked:
            boxes.difference_update(moving)
            boxes.update((x + dx, y + dy) for x, y in moving)
            player = target
    return sum(100 * y + x for x, y in boxes)


assert solve("#####\n#@O.#\n#####\n\n>") == 103
assert solve("#####\n#@O.#\n#####\n\n>>", True) == 105
assert solve("#####\n#.#.#\n#.O.#\n#.@.#\n#####\n\n^", True) == 204
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
