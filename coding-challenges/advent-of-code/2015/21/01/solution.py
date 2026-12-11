from itertools import combinations
from pathlib import Path


def wins(hp, damage, armour, boss):
    boss_hp, boss_damage, boss_armour = boss
    hit = max(1, damage - boss_armour)
    boss_hit = max(1, boss_damage - armour)
    return (boss_hp + hit - 1) // hit <= (hp + boss_hit - 1) // boss_hit


def solve(source, losing=False):
    stats = dict(line.split(":") for line in source.splitlines() if line.strip())
    boss = tuple(int(stats[key]) for key in ("Hit Points", "Damage", "Armor"))
    assert boss[0] > 0 and min(boss[1:]) >= 0
    weapons = [(8, 4, 0), (10, 5, 0), (25, 6, 0), (40, 7, 0), (74, 8, 0)]
    armour = [(0, 0, 0), (13, 0, 1), (31, 0, 2), (53, 0, 3), (75, 0, 4), (102, 0, 5)]
    rings = [(25, 1, 0), (50, 2, 0), (100, 3, 0), (20, 0, 1), (40, 0, 2), (80, 0, 3)]
    costs = []
    for weapon in weapons:
        for suit in armour:
            for count in range(3):
                for chosen in combinations(rings, count):
                    cost, damage, defence = map(sum, zip(weapon, suit, *chosen))
                    if wins(100, damage, defence, boss) != losing:
                        costs.append(cost)
    return max(costs) if losing else min(costs)


assert wins(8, 5, 5, (12, 7, 2))
assert wins(100, 1, 100, (100, 1, 100))
assert not wins(100, 1, 100, (101, 1, 100))
assert solve("Hit Points: 104\nDamage: 8\nArmor: 1\n") == 78
assert solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", True) == 148
print(f"Python: {solve(Path('../input.txt').read_text())}")
