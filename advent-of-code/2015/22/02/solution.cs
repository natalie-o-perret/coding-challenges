using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

static State Effects(State s) =>
    s with
    {
        Mana = s.Mana + (s.Recharge > 0 ? 101 : 0),
        Boss = s.Boss - (s.Poison > 0 ? 3 : 0),
        Shield = Math.Max(0, s.Shield - 1),
        Poison = Math.Max(0, s.Poison - 1),
        Recharge = Math.Max(0, s.Recharge - 1),
    };

static int LeastMana(int boss, int damage, bool hard = false, int hp = 50, int mana = 500)
{
    var queue = new PriorityQueue<State, int>();
    queue.Enqueue(new(hp, mana, boss, 0, 0, 0), 0);
    var seen = new Dictionary<State, int>();
    int[] costs = [53, 73, 113, 173, 229];
    while (queue.TryDequeue(out var state, out int spent))
    {
        if (seen.TryGetValue(state, out int previous) && previous <= spent)
            continue;
        seen[state] = spent;
        if (state.Boss <= 0)
            return spent;
        state = state with { Hp = state.Hp - (hard ? 1 : 0) };
        if (state.Hp <= 0)
            continue;
        var s = Effects(state);
        if (s.Boss <= 0)
            return spent;
        for (int spell = 0; spell < costs.Length; spell++)
        {
            int cost = costs[spell];
            if (
                s.Mana < cost
                || spell == 2 && s.Shield > 0
                || spell == 3 && s.Poison > 0
                || spell == 4 && s.Recharge > 0
            )
                continue;
            var next = s with
            {
                Hp = s.Hp + (spell == 1 ? 2 : 0),
                Mana = s.Mana - cost,
                Boss =
                    s.Boss
                    - (
                        spell == 0 ? 4
                        : spell == 1 ? 2
                        : 0
                    ),
                Shield = spell == 2 ? 6 : s.Shield,
                Poison = spell == 3 ? 6 : s.Poison,
                Recharge = spell == 4 ? 5 : s.Recharge,
            };
            if (next.Boss > 0)
            {
                next = Effects(next);
                if (next.Boss > 0)
                    next = next with
                    {
                        Hp = next.Hp - Math.Max(1, damage - (next.Shield > 0 ? 7 : 0)),
                    };
            }
            // Generated wins must compete with cheaper queued paths.
            if (next.Hp > 0)
                queue.Enqueue(next, spent + cost);
        }
    }
    return -1;
}

static int Solve(string source, bool hard = true)
{
    var stats = source
        .Split('\n', StringSplitOptions.RemoveEmptyEntries)
        .Where(line => !string.IsNullOrWhiteSpace(line))
        .Select(line => line.Split(':'))
        .ToDictionary(parts => parts[0].Trim(), parts => int.Parse(parts[1]));
    int hp = stats["Hit Points"],
        damage = stats["Damage"];
    if (hp <= 0 || damage < 0)
        throw new ArgumentException("Invalid boss stats");
    return LeastMana(hp, damage, hard);
}

if (
    Effects(new(10, 0, 9, 1, 1, 1)) != new State(10, 101, 6, 0, 0, 0)
    || LeastMana(13, 8, hp: 10, mana: 250) != 226
    || LeastMana(14, 8, hp: 10, mana: 250) != 641
    || LeastMana(4, 100, hp: 1, mana: 53) != 53
    || LeastMana(1, 8, true, hp: 1) != -1
    || Solve("Hit Points: 55\nDamage: 8\n", false) != 953
    || Solve("Hit Points: 55\nDamage: 8\n") != 1289
)
    throw new Exception("Wizard tests failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");

record struct State(int Hp, int Mana, int Boss, int Shield, int Poison, int Recharge);
