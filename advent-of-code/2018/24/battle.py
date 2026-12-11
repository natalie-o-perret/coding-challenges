import re


def parse(source):
    groups, team, initiatives = [], None, set()
    pattern = r"(\d+) units each with (\d+) hit points(?: \(([^)]+)\))? with an attack that does (\d+) ([a-z]+) damage at initiative (\d+)"
    for line in source.splitlines():
        line = line.strip()
        if not line:
            continue
        if line in ("Immune System:", "Infection:"):
            team = int(line == "Infection:")
            continue
        m = re.fullmatch(pattern, line)
        if team is None or not m:
            raise ValueError("Invalid army group")
        units, hp, traits, attack, kind, initiative = m.groups()
        units, hp, attack, initiative = map(int, (units, hp, attack, initiative))
        if min(units, hp, attack, initiative) <= 0 or initiative in initiatives:
            raise ValueError("Positive values and unique initiatives required")
        initiatives.add(initiative)
        weak, immune = set(), set()
        for trait in (traits or "").split("; "):
            if not trait:
                continue
            if trait.startswith("weak to "):
                weak.update(trait[8:].split(", "))
            elif trait.startswith("immune to "):
                immune.update(trait[10:].split(", "))
            else:
                raise ValueError("Invalid trait")
        if weak & immune:
            raise ValueError("Conflicting traits")
        groups.append((team, units, hp, attack, kind, initiative, weak, immune))
    if {g[0] for g in groups} != {0, 1}:
        raise ValueError("Both armies required")
    return groups


def fight(groups, boost=0):
    units = [g[1] for g in groups]

    def power(i):
        return units[i] * (groups[i][3] + (boost if groups[i][0] == 0 else 0))

    def damage(i, j):
        kind = groups[i][4]
        return (
            0 if kind in groups[j][7] else power(i) * (2 if kind in groups[j][6] else 1)
        )

    while True:
        alive = [i for i, n in enumerate(units) if n]
        teams = {groups[i][0] for i in alive}
        if len(teams) == 1:
            return teams.pop(), sum(units)
        targets, chosen = {}, set()
        for i in sorted(alive, key=lambda i: (power(i), groups[i][5]), reverse=True):
            candidates = [
                j
                for j in alive
                if groups[j][0] != groups[i][0] and j not in chosen and damage(i, j)
            ]
            if candidates:
                j = max(
                    candidates, key=lambda j: (damage(i, j), power(j), groups[j][5])
                )
                targets[i] = j
                chosen.add(j)
        killed = 0
        for i in sorted(targets, key=lambda i: groups[i][5], reverse=True):
            j = targets[i]
            loss = min(units[j], damage(i, j) // groups[j][2])
            units[j] -= loss
            killed += loss
        if not killed:
            return -1, sum(units)


def minimum_winning_boost(groups):
    # Beyond this bound powers have fixed order for every surviving unit count and immune hits kill whole groups.
    bound = 1 + max(
        max(g[1] for g in groups) * max(g[3] for g in groups),
        max(g[1] * g[2] for g in groups if g[0] == 1),
    )
    for boost in range(bound + 1):
        winner, units = fight(groups, boost)
        if winner == 0:
            return units
    raise ValueError("No winning boost")


WIN = "Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1"
STALEMATE = WIN.replace("10 fire", "1 fire")


def check():
    nonmonotonic = "Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1"
    groups = parse(nonmonotonic)
    assert fight(groups)[1] == 16
    assert fight(groups, 11) == (0, 5)
    assert fight(groups, 14)[0] == -1
    assert minimum_winning_boost(groups) == 5
    assert fight(parse(WIN)) == (0, 1)
    assert minimum_winning_boost(parse(WIN)) == 1
    assert fight(parse(STALEMATE)) == (-1, 2)
