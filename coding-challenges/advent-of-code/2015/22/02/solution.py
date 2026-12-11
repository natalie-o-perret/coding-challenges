import heapq
from pathlib import Path


def effects(state):
    hp, mana, boss, shield, poison, recharge = state
    return (
        hp,
        mana + (101 if recharge else 0),
        boss - (3 if poison else 0),
        max(0, shield - 1),
        max(0, poison - 1),
        max(0, recharge - 1),
    )


def least_mana(boss, damage, hard=False, hp=50, mana=500):
    queue = [(0, (hp, mana, boss, 0, 0, 0))]
    seen = {}
    while queue:
        spent, state = heapq.heappop(queue)
        if seen.get(state, spent + 1) <= spent:
            continue
        seen[state] = spent
        # Generated wins still compete with cheaper queued paths.
        if state[2] <= 0:
            return spent
        h, m, b, s, p, r = state
        h -= hard
        if h <= 0:
            continue
        h, m, b, s, p, r = effects((h, m, b, s, p, r))
        if b <= 0:
            return spent
        for spell, cost in enumerate((53, 73, 113, 173, 229)):
            if (
                m < cost
                or (spell == 2 and s)
                or (spell == 3 and p)
                or (spell == 4 and r)
            ):
                continue
            nxt = (
                h + (2 if spell == 1 else 0),
                m - cost,
                b - (4 if spell == 0 else 2 if spell == 1 else 0),
                6 if spell == 2 else s,
                6 if spell == 3 else p,
                5 if spell == 4 else r,
            )
            if nxt[2] > 0:
                nh, nm, nb, ns, np, nr = effects(nxt)
                if nb > 0:
                    nh -= max(1, damage - (7 if ns else 0))
                nxt = (nh, nm, nb, ns, np, nr)
            if nxt[0] > 0:
                heapq.heappush(queue, (spent + cost, nxt))
    return -1


def solve(source, hard=True):
    stats = dict(line.split(":") for line in source.splitlines() if line.strip())
    hp, damage = (int(stats[key]) for key in ("Hit Points", "Damage"))
    assert hp > 0 and damage >= 0
    return least_mana(hp, damage, hard)


assert effects((10, 0, 9, 1, 1, 1)) == (10, 101, 6, 0, 0, 0)
assert least_mana(13, 8, hp=10, mana=250) == 226
assert least_mana(14, 8, hp=10, mana=250) == 641
assert least_mana(4, 100, hp=1, mana=53) == 53
assert least_mana(1, 8, True, hp=1) == -1
assert solve("Hit Points: 55\nDamage: 8\n", False) == 953
assert solve("Hit Points: 55\nDamage: 8\n") == 1289
print(f"Python: {solve(Path('../input.txt').read_text())}")
