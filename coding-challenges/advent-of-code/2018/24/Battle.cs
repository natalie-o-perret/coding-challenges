using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

public record Group(int Team, long Units, long HP, long Attack, string Kind, long Initiative, HashSet<string> Weak, HashSet<string> Immune);
public static class Battle
{
    // shortcut: group values fit 1..10^6 and at most 10^4 groups, widen the bounds for larger armies.
    public static Group[] Parse(string source)
    {
        var groups = new List<Group>();
        int team = -1;
        var seen = new HashSet<long>();
        foreach (var raw in source.Split('\n'))
        {
            var line = raw.Trim();
            if (line == "") continue;
            if (line == "Immune System:") { team = 0; continue; }
            if (line == "Infection:") { team = 1; continue; }
            var m = Regex.Match(line, @"^(\d+) units each with (\d+) hit points(?: \(([^)]+)\))? with an attack that does (\d+) ([a-z]+) damage at initiative (\d+)$");
            if (!m.Success || team < 0) throw new ArgumentException("Invalid group");
            long Number(int i) { long n = long.Parse(m.Groups[i].Value); if (n <= 0 || n > 1000000) throw new ArgumentException("Group values must be in 1..1000000"); return n; }
            var g = new Group(team, Number(1), Number(2), Number(4), m.Groups[5].Value, Number(6), new(), new());
            if (!seen.Add(g.Initiative)) throw new ArgumentException("Duplicate initiative");
            foreach (var trait in m.Groups[3].Value.Split("; "))
            {
                if (trait == "") continue;
                var target = trait.StartsWith("weak to ") ? g.Weak : trait.StartsWith("immune to ") ? g.Immune : throw new ArgumentException("Invalid trait");
                target.UnionWith(trait[(trait.StartsWith("weak to ") ? 8 : 10)..].Split(", "));
            }
            if (g.Weak.Overlaps(g.Immune)) throw new ArgumentException("Conflicting traits");
            groups.Add(g);
        }
        if (!groups.Any(g => g.Team == 0) || !groups.Any(g => g.Team == 1) || groups.Count > 10000) throw new ArgumentException("Both armies required, maximum 10000 groups");
        return groups.ToArray();
    }
    public static (int Winner, long Units) Fight(Group[] groups, long boost = 0)
    {
        var units = groups.Select(g => g.Units).ToArray();
        long Power(int i) => units[i] * (groups[i].Attack + (groups[i].Team == 0 ? boost : 0));
        long Damage(int i, int j) => groups[j].Immune.Contains(groups[i].Kind) ? 0 : Power(i) * (groups[j].Weak.Contains(groups[i].Kind) ? 2 : 1);
        while (true)
        {
            var alive = Enumerable.Range(0, groups.Length).Where(i => units[i] > 0).ToArray();
            if (alive.All(i => groups[i].Team == groups[alive[0]].Team)) return (groups[alive[0]].Team, units.Sum());
            var chosen = new HashSet<int>();
            var targets = new Dictionary<int, int>();
            foreach (int i in alive.OrderByDescending(Power).ThenByDescending(i => groups[i].Initiative))
            {
                var candidates = alive.Where(j => groups[i].Team != groups[j].Team && !chosen.Contains(j) && Damage(i, j) > 0)
                    .OrderByDescending(j => Damage(i, j)).ThenByDescending(Power).ThenByDescending(j => groups[j].Initiative).ToArray();
                if (candidates.Length > 0) { targets[i] = candidates[0]; chosen.Add(candidates[0]); }
            }
            long killed = 0;
            foreach (int i in targets.Keys.OrderByDescending(i => groups[i].Initiative))
            {
                int j = targets[i]; long loss = Math.Min(units[j], Damage(i, j) / groups[j].HP);
                units[j] -= loss; killed += loss;
            }
            if (killed == 0) return (-1, units.Sum());
        }
    }
    public static long MinimumWinningBoost(Group[] groups)
    {
        // The bound fixes every possible power ordering and makes immune hits kill whole groups.
        long bound = 1 + Math.Max(groups.Max(g => g.Units) * groups.Max(g => g.Attack), groups.Where(g => g.Team == 1).Max(g => g.Units * g.HP));
        for (long boost = 0; boost <= bound; boost++) { var result = Fight(groups, boost); if (result.Winner == 0) return result.Units; }
        throw new ArgumentException("No winning boost");
    }
    public static void Check()
    {
        const string nonmonotonic = "Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1";
        var groups = Parse(nonmonotonic);
        if (Fight(groups).Units != 16 || Fight(groups, 11) != (0, 5L) || Fight(groups, 14).Winner != -1 || MinimumWinningBoost(groups) != 5) throw new Exception("Nonmonotonic boost test");
        const string win = "Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1";
        if (Fight(Parse(win)) != (0, 1L) || MinimumWinningBoost(Parse(win)) != 1 || Fight(Parse(win.Replace("10 fire", "1 fire"))) != (-1, 2L)) throw new Exception("Battle test");
    }
}
