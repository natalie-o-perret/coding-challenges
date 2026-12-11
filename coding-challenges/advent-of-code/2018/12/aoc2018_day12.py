def parse(text):
    lines = text.strip().splitlines()
    if not lines or not lines[0].startswith("initial state: "):
        raise ValueError("Missing initial state")
    initial = lines[0][15:]
    if not initial or any(c not in ".#" for c in initial):
        raise ValueError("Invalid initial state")
    rules = set()
    seen = set()
    for line in lines[1:]:
        if not line.strip():
            continue
        if (
            len(line) != 10
            or line[5:9] != " => "
            or any(c not in ".#" for c in line[:5] + line[9])
        ):
            raise ValueError("Invalid rule")
        mask = int(line[:5].replace(".", "0").replace("#", "1"), 2)
        if mask in seen:
            raise ValueError("Duplicate rule")
        seen.add(mask)
        if line[9] == "#":
            rules.add(mask)
    if 0 in rules:
        raise ValueError("Infinite plant background")
    return {i for i, c in enumerate(initial) if c == "#"}, rules


def grow(state, rules, target):
    seen = {}
    generation = 0
    while generation < target and state:
        origin = min(state)
        shape = tuple(sorted(x - origin for x in state))
        if shape in seen:
            old_generation, old_origin = seen[shape]
            count = (target - generation) // (generation - old_generation)
            if count:
                state = {x + count * (origin - old_origin) for x in state}
                generation += count * (generation - old_generation)
                seen.clear()
                continue
        seen[shape] = generation, origin
        state = {
            i
            for i in range(min(state) - 2, max(state) + 3)
            if sum((1 << (2 - d)) for d in range(-2, 3) if i + d in state) in rules
        }
        generation += 1
    return sum(state)


def checks():
    assert grow({0}, {2, 4, 6}, 20) == -10
    assert grow({0}, {2, 4, 6}, 50000000000) == -25000000000
    assert grow({0}, {8}, 50000000000) == 50000000000
    assert grow({0}, {2}, 50000000000) == -50000000000
    assert grow({0}, set(), 20) == 0
    assert grow({0, 2}, {4}, 0) == 2
