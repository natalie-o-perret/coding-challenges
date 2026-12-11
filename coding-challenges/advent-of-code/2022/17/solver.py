SHAPES = [
    ((0, 0), (1, 0), (2, 0), (3, 0)),
    ((1, 0), (0, 1), (1, 1), (2, 1), (1, 2)),
    ((0, 0), (1, 0), (2, 0), (2, 1), (2, 2)),
    ((0, 0), (0, 1), (0, 2), (0, 3)),
    ((0, 0), (1, 0), (0, 1), (1, 1)),
]


def tower(source, count):
    jets = source.strip()
    assert jets and set(jets) <= {"<", ">"}
    occupied, top, jet, rock, extra, seen = set(), 0, 0, 0, 0, {}
    window, queries, skipped = 64, [], False
    while rock < count:
        shape = SHAPES[rock % 5]
        x, y = 2, top + 4

        def fits(a, b, shape=shape, occupied=occupied):
            return all(
                0 <= a + dx < 7 and b + dy > 0 and (a + dx, b + dy) not in occupied
                for dx, dy in shape
            )

        lowest_query = y
        while True:
            # Every shape starts at local y=0, so this bounds both collision probes.
            lowest_query = min(lowest_query, y - 1)
            dx = -1 if jets[jet] == "<" else 1
            jet = (jet + 1) % len(jets)
            if fits(x + dx, y):
                x += dx
            if fits(x, y - 1):
                y -= 1
            else:
                occupied.update((x + dx, y + dy) for dx, dy in shape)
                top = max(top, max(y + dy for _, dy in shape))
                break
        rock += 1
        if skipped:
            continue
        queries.append(lowest_query)
        if top < window:
            continue
        profile = tuple(
            sum(1 << x for x in range(7) if (x, y) in occupied)
            for y in range(top - window + 1, top + 1)
        )
        key = rock % 5, jet, profile
        if key in seen:
            previous, height, first_query = seen[key]
            # No query below the matching window makes each future period a translation.
            if min(queries[first_query:]) > height - window:
                repeats = (count - rock) // (rock - previous)
                rock += repeats * (rock - previous)
                extra += repeats * (top - height)
                skipped = True
            else:
                window *= 2
                seen.clear()
                queries.clear()
        else:
            seen[key] = rock, top, len(queries)
    return top + extra


def solve(source, part):
    return tower(source, 2022 if part == 1 else 1000000000000)
