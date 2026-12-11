from collections import defaultdict, deque


def neighbours(p, width, length):
    x, y = p % width, p // width
    for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
        if 0 <= nx < width and 0 <= ny < length // width:
            yield ny * width + nx


def parse(text):
    rows = text.rstrip("\r\n").splitlines()
    if not rows or any(
        c not in " #.ABCDEFGHIJKLMNOPQRSTUVWXYZ" for row in rows for c in row
    ):
        raise ValueError("Invalid portal maze")
    width = max(map(len, rows)) + 2
    grid = list(
        " " * width
        + "".join(" " + row.ljust(width - 2) + " " for row in rows)
        + " " * width
    )
    exterior, queue = {0}, deque([0])
    while queue:
        for p in neighbours(queue.popleft(), width, len(grid)):
            if grid[p] == " " and p not in exterior:
                exterior.add(p)
                queue.append(p)
    groups, used = defaultdict(list), set()
    for p, cell in enumerate(grid):
        if cell != ".":
            continue
        x, y = p % width, p // width
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            coords = [(x + k * dx, y + k * dy) for k in (1, 2, 3)]
            if not all(
                0 <= nx < width and 0 <= ny < len(grid) // width
                for nx, ny in coords[:2]
            ):
                continue
            a, b = (ny * width + nx for nx, ny in coords[:2])
            if not ("A" <= grid[a] <= "Z" and "A" <= grid[b] <= "Z"):
                continue
            label = grid[a] + grid[b] if dx + dy > 0 else grid[b] + grid[a]
            nx, ny = coords[2]
            outer = (
                not (0 <= nx < width and 0 <= ny < len(grid) // width)
                or ny * width + nx in exterior
            )
            groups[label].append((p, outer))
            used.update((a, b))
    if used != {i for i, c in enumerate(grid) if "A" <= c <= "Z"}:
        raise ValueError("Unattached portal label")
    for terminal in ("AA", "ZZ"):
        if len(groups[terminal]) != 1 or not groups[terminal][0][1]:
            raise ValueError("Invalid terminal portal")
    positions = [groups["AA"][0][0], groups["ZZ"][0][0]]
    mates, inner = [0, 1], [False, False]
    for label, entries in groups.items():
        if label in ("AA", "ZZ"):
            continue
        if len(entries) != 2 or entries[0][1] == entries[1][1]:
            raise ValueError("Portal needs inner and outer entrances")
        i = len(positions)
        positions.extend(p for p, _ in entries)
        mates.extend((i + 1, i))
        inner.extend(not outer for _, outer in entries)
    if len(set(positions)) != len(positions):
        raise ValueError("Overlapping portal entrances")
    return grid, width, positions, mates, inner


def corridors(grid, width, positions, positive):
    n = len(positions)
    result = [[-1] * n for _ in range(n)]
    indexes = {p: i for i, p in enumerate(positions)}
    for i, start in enumerate(positions):
        result[i][i] = 0
        if positive and i < 2:
            continue
        queue, seen = deque([(start, 0)]), {start}
        while queue:
            p, d = queue.popleft()
            if p in indexes:
                result[i][indexes[p]] = d
                if p != start:
                    continue
            for q in neighbours(p, width, len(grid)):
                if (
                    grid[q] == "."
                    and q not in seen
                    and not (positive and q in positions[:2])
                ):
                    seen.add(q)
                    queue.append((q, d + 1))
    return result


def improve(matrix, i, j, value):
    if value >= 0 and (matrix[i][j] < 0 or value < matrix[i][j]):
        matrix[i][j] = value
        return True
    return False


def close(matrix):
    for k in range(len(matrix)):
        for i in range(len(matrix)):
            if matrix[i][k] >= 0:
                for j in range(len(matrix)):
                    if matrix[k][j] >= 0:
                        improve(matrix, i, j, matrix[i][k] + matrix[k][j])


def recursive(root, positive, mates, inner):
    for i in range(2, len(mates)):
        if not inner[i]:
            for j in range(len(mates)):
                if i != j:
                    root[i][j] = root[j][i] = -1
    # Balanced excursions reach a fixed point, with no bound on nesting depth.
    while True:
        close(positive)
        changed = False
        for i in range(2, len(mates)):
            if inner[i]:
                for j in range(2, len(mates)):
                    d = positive[mates[i]][j]
                    if not inner[j] and d >= 0:
                        changed |= improve(positive, i, mates[j], d + 2)
        if not changed:
            break
    for i in range(2, len(mates)):
        if inner[i]:
            for j in range(2, len(mates)):
                if not inner[j] and positive[mates[i]][j] >= 0:
                    improve(root, i, mates[j], positive[mates[i]][j] + 2)
    close(root)
    return root[0][1]


def answer(text, part2):
    grid, width, positions, mates, inner = parse(text)
    root = corridors(grid, width, positions, False)
    if part2:
        return recursive(root, corridors(grid, width, positions, True), mates, inner)
    for i in range(2, len(mates)):
        improve(root, i, mates[i], 1)
    close(root)
    return root[0][1]


SAMPLE = "         A\n         A\n  #######.#########\n  #######.........#\n  #######.#######.#\n  #######.#######.#\n  #######.#######.#\n  #####  B    ###.#\nBC...##  C    ###.#\n  ##.##       ###.#\n  ##...DE  F  ###.#\n  #####    G  ###.#\n  #########.#####.#\nDE..#######...###.#\n  #.#########.###.#\nFG..#########.....#\n  ###########.#####\n             Z\n             Z"


def checks():
    assert answer(SAMPLE, False) == 23
    assert answer(SAMPLE, True) == 26
    root = [[0 if i == j else -1 for j in range(10)] for i in range(10)]
    for i, j in ((0, 2), (3, 4), (5, 7), (6, 9), (8, 1)):
        root[i][j] = root[j][i] = 1
    positive = [
        [v if i >= 2 and j >= 2 or i == j else -1 for j, v in enumerate(row)]
        for i, row in enumerate(root)
    ]
    assert (
        recursive(
            root,
            positive,
            [0, 1, 3, 2, 5, 4, 7, 6, 9, 8],
            [False, False] + [True, False] * 4,
        )
        == 9
    )
    root = [[0 if i == j else -1 for j in range(4)] for i in range(4)]
    root[0][2] = root[2][1] = 1
    positive = [[0 if i == j else -1 for j in range(4)] for i in range(4)]
    assert recursive(root, positive, [0, 1, 3, 2], [False, False, False, True]) == -1
