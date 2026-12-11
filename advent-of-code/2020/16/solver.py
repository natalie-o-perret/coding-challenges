import re


def solve(source, part):
    sections = source.strip().split("\n\n")
    if len(sections) != 3:
        raise ValueError("Invalid ticket sections")
    rules = []
    for line in sections[0].splitlines():
        match = re.fullmatch(r"([a-z ]+): ([0-9]+)-([0-9]+) or ([0-9]+)-([0-9]+)", line)
        if not match:
            raise ValueError("Invalid field rule")
        name, *bounds = match.groups()
        a, b, c, d = map(int, bounds)
        if a > b or c > d or name in [r[0] for r in rules]:
            raise ValueError("Invalid field bounds/name")
        rules.append((name, a, b, c, d))

    def ticket(line):
        if not re.fullmatch(r"[0-9]+(?:,[0-9]+)*", line):
            raise ValueError("Invalid ticket")
        values = list(map(int, line.split(",")))
        if len(values) != len(rules):
            raise ValueError("Ticket width mismatch")
        return values

    own = sections[1].splitlines()
    nearby = sections[2].splitlines()
    if (
        len(own) != 2
        or own[0] != "your ticket:"
        or not nearby
        or nearby[0] != "nearby tickets:"
    ):
        raise ValueError("Invalid ticket headers")
    mine = ticket(own[1])
    tickets = [ticket(t) for t in nearby[1:]]

    def accepts(rule, n):
        _, a, b, c, d = rule
        return a <= n <= b or c <= n <= d

    invalid = [n for t in tickets for n in t if not any(accepts(r, n) for r in rules)]
    if part == 1:
        return sum(invalid)
    valid = [mine] + [
        t for t in tickets if all(any(accepts(r, n) for r in rules) for n in t)
    ]
    candidates = [
        {i for i, r in enumerate(rules) if all(accepts(r, t[col]) for t in valid)}
        for col in range(len(rules))
    ]
    solutions = []

    def search(mapping, used):
        if len(solutions) > 1:
            return
        if len(mapping) == len(rules):
            solutions.append(mapping.copy())
            return
        col = min(
            (c for c in range(len(rules)) if c not in mapping),
            key=lambda c: len(candidates[c] - used),
        )
        for rule in candidates[col] - used:
            mapping[col] = rule
            search(mapping, used | {rule})
            del mapping[col]

    search({}, set())
    if len(solutions) != 1:
        raise ValueError("Field assignment is impossible or ambiguous")
    answer = 1
    for col, rule in solutions[0].items():
        if rules[rule][0].startswith("departure"):
            answer *= mine[col]
    return answer


SAMPLE = "departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9"
assert solve(SAMPLE, 1) == 0
assert solve(SAMPLE, 2) == 12
ERROR_SAMPLE = "class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12"
assert solve(ERROR_SAMPLE, 1) == 71
try:
    solve(
        "a: 0-9 or 20-30\nb: 0-9 or 20-30\n\nyour ticket:\n1,2\n\nnearby tickets:\n3,4",
        2,
    )
except ValueError:
    pass
else:
    raise AssertionError("Ambiguous assignments must be rejected")
