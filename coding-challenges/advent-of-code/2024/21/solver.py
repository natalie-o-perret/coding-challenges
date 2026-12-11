NUM = [
    (c, x, y)
    for y, row in enumerate(("789", "456", "123", " 0A"))
    for x, c in enumerate(row)
    if c != " "
]
DIR = [
    (c, x, y)
    for y, row in enumerate((" ^A", "<v>"))
    for x, c in enumerate(row)
    if c != " "
]
COMMANDS = "A^v<>"


def costs(pad, lower):
    positions = {(x, y): i for i, (_, x, y) in enumerate(pad)}
    result = {}
    for source, (a, _, _) in enumerate(pad):
        distances = [10**30] * (len(pad) * 5)
        distances[source * 5] = 0
        remaining = set(range(len(distances)))
        while remaining:
            state = min(remaining, key=distances.__getitem__)
            remaining.remove(state)
            p, last = divmod(state, 5)
            _, x, y = pad[p]
            for command, dx, dy in (
                ("^", 0, -1),
                ("v", 0, 1),
                ("<", -1, 0),
                (">", 1, 0),
            ):
                if (x + dx, y + dy) in positions:
                    v = positions[x + dx, y + dy] * 5 + COMMANDS.index(command)
                    distances[v] = min(
                        distances[v], distances[state] + lower[COMMANDS[last], command]
                    )
        for target, (b, _, _) in enumerate(pad):
            result[a, b] = min(
                distances[target * 5 + k] + lower[c, "A"]
                for k, c in enumerate(COMMANDS)
            )
    return result


def solve(text, depth):
    lower = {(a, b): 1 for a in COMMANDS for b in COMMANDS}
    for _ in range(depth):
        lower = costs(DIR, lower)
    numeric = costs(NUM, lower)
    total = 0
    for code in text.splitlines():
        assert code.endswith("A") and code[:-1].isascii() and code[:-1].isdigit()
        total += int(code[:-1]) * sum(numeric[a, b] for a, b in zip("A" + code, code))
    return total
