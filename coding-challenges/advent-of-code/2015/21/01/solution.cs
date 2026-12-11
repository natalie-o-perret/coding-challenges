using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

static bool Wins(int hp, int damage, int armour, int[] boss)
{
    int hit = Math.Max(1, damage - boss[2]);
    int bossHit = Math.Max(1, boss[1] - armour);
    return (boss[0] + hit - 1) / hit <= (hp + bossHit - 1) / bossHit;
}

static int Solve(string source, bool losing = false)
{
    var stats = source
        .Split('\n', StringSplitOptions.RemoveEmptyEntries)
        .Where(line => !string.IsNullOrWhiteSpace(line))
        .Select(line => line.Split(':'))
        .ToDictionary(parts => parts[0].Trim(), parts => int.Parse(parts[1]));
    int[] boss = [stats["Hit Points"], stats["Damage"], stats["Armor"]];
    if (boss[0] <= 0 || boss[1] < 0 || boss[2] < 0)
        throw new ArgumentException("Invalid boss stats");
    (int Cost, int Damage, int Armour)[] weapons =
    [
        (8, 4, 0),
        (10, 5, 0),
        (25, 6, 0),
        (40, 7, 0),
        (74, 8, 0),
    ];
    (int Cost, int Damage, int Armour)[] suits =
    [
        (0, 0, 0),
        (13, 0, 1),
        (31, 0, 2),
        (53, 0, 3),
        (75, 0, 4),
        (102, 0, 5),
    ];
    (int Cost, int Damage, int Armour)[] rings =
    [
        (0, 0, 0),
        (25, 1, 0),
        (50, 2, 0),
        (100, 3, 0),
        (20, 0, 1),
        (40, 0, 2),
        (80, 0, 3),
    ];
    var costs = new List<int>();
    foreach (var weapon in weapons)
    foreach (var suit in suits)
        for (int i = 0; i < rings.Length; i++)
        for (int j = i == 0 ? 0 : i + 1; j < rings.Length; j++)
            if (
                Wins(
                    100,
                    weapon.Damage + suit.Damage + rings[i].Damage + rings[j].Damage,
                    weapon.Armour + suit.Armour + rings[i].Armour + rings[j].Armour,
                    boss
                ) != losing
            )
                costs.Add(weapon.Cost + suit.Cost + rings[i].Cost + rings[j].Cost);
    return losing ? costs.Max() : costs.Min();
}

if (
    !Wins(8, 5, 5, [12, 7, 2])
    || !Wins(100, 1, 100, [100, 1, 100])
    || Wins(100, 1, 100, [101, 1, 100])
    || Solve("Hit Points: 104\nDamage: 8\nArmor: 1\n") != 78
    || Solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", true) != 148
)
    throw new Exception("Shop tests failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
