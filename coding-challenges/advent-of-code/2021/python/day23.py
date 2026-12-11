import re
from heapq import heappop, heappush


def solve(source, part):
    lines = [line.strip() for line in source.splitlines() if line.strip()]
    if (
        len(lines) not in (5, 7)
        or lines[0] != "#############"
        or lines[-1] != "#########"
        or not re.fullmatch(r"#[ABCD.]{11}#", lines[1])
    ):
        raise ValueError("invalid burrow outline")
    hall = tuple(lines[1][1:-1])
    rows = []
    for i, line in enumerate(lines[2:-1]):
        pattern = (
            r"###[ABCD.]#[ABCD.]#[ABCD.]#[ABCD.]###"
            if i == 0
            else r"#[ABCD.]#[ABCD.]#[ABCD.]#[ABCD.]#"
        )
        if not re.fullmatch(pattern, line):
            raise ValueError("invalid burrow room row")
        rows.append(re.findall(r"[ABCD.]", line))
    if any(hall[door] != "." for door in (2, 4, 6, 8)):
        raise ValueError("invalid burrow")
    if part == 2 and len(rows) == 2:
        rows[1:1] = [list("DCBA"), list("DBAC")]
    depth = len(rows)
    rooms = tuple(rows[d][r] for r in range(4) for d in range(depth))
    if any((hall + rooms).count(kind) != depth for kind in "ABCD"):
        raise ValueError("incorrect amphipod counts")
    for r in range(4):
        occupied = False
        for value in rooms[r * depth : (r + 1) * depth]:
            if value != ".":
                occupied = True
            elif occupied:
                raise ValueError("amphipods cannot float above empty room cells")
    start = hall + rooms
    goal = tuple("." * 11 + "".join(kind * depth for kind in "ABCD"))
    costs, queue = {start: 0}, [(0, start)]
    doors, stops = (2, 4, 6, 8), (0, 1, 3, 5, 7, 9, 10)

    def clear(state, a, b):
        step = 1 if b > a else -1
        return all(
            state[position] == "." for position in range(a + step, b + step, step)
        )

    def destination(state, room, kind):
        cells = state[11 + room * depth : 11 + (room + 1) * depth]
        if any(value not in (".", kind) for value in cells):
            return None
        empty = [i for i, value in enumerate(cells) if value == "."]
        return max(empty) if empty else None

    while queue:
        cost, state = heappop(queue)
        if costs[state] != cost:
            continue
        if state == goal:
            return cost
        moves = []
        for position, kind in enumerate(state[:11]):
            if kind == ".":
                continue
            room = ord(kind) - ord("A")
            target = destination(state, room, kind)
            if target is not None and clear(state, position, doors[room]):
                moves.append(
                    (
                        position,
                        11 + room * depth + target,
                        abs(position - doors[room]) + target + 1,
                        room,
                    )
                )
        for room, door in enumerate(doors):
            cells = state[11 + room * depth : 11 + (room + 1) * depth]
            occupied = [i for i, kind in enumerate(cells) if kind != "."]
            if not occupied:
                continue
            top = min(occupied)
            kind = cells[top]
            home = ord(kind) - ord("A")
            if room == home and all(value == kind for value in cells[top:]):
                continue
            origin = 11 + room * depth + top
            if room != home:
                target = destination(state, home, kind)
                if target is not None and clear(state, door, doors[home]):
                    moves.append(
                        (
                            origin,
                            11 + home * depth + target,
                            top + target + 2 + abs(door - doors[home]),
                            home,
                        )
                    )
            for position in stops:
                if clear(state, door, position):
                    moves.append(
                        (origin, position, top + 1 + abs(door - position), home)
                    )
        for origin, target, distance, home in moves:
            changed = list(state)
            changed[target], changed[origin] = state[origin], "."
            following = tuple(changed)
            candidate = cost + distance * 10**home
            if candidate < costs.get(following, float("inf")):
                costs[following] = candidate
                heappush(queue, (candidate, following))
    raise ValueError("burrow has no solution")
