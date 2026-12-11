using System;
using System.Collections.Generic;
using System.Linq;
public static class Puzzle
{
    public static List<string> Ancestors(Dictionary<string, string> tree, string node)
    {
        var seen = new HashSet<string> { node }; var path = new List<string>();
        while (tree.TryGetValue(node, out var parent))
        {
            node = parent;
            if (!seen.Add(node)) throw new ArgumentException("orbit cycle");
            path.Add(node);
        }
        return path;
    }
    public static long Solve(string text, int part)
    {
        var tree = new Dictionary<string, string>();
        foreach (var line in text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
        {
            var pair = line.Split(')');
            if (pair.Length != 2 || pair.Any(string.IsNullOrEmpty) || !tree.TryAdd(pair[1], pair[0])) throw new ArgumentException("invalid orbit");
        }
        if (part == 1) return tree.Keys.Sum(n => Ancestors(tree, n).Count);
        if (!tree.ContainsKey("YOU") || !tree.ContainsKey("SAN")) throw new ArgumentException("missing endpoints");
        var a = Ancestors(tree, "YOU"); var b = Ancestors(tree, "SAN");
        return a.Intersect(b).Min(n => a.IndexOf(n) + b.IndexOf(n));
    }
    public static bool Check()
    {
        const string sample = "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L";
        return Solve(sample, 1) == 42 && Solve(sample + " K)YOU I)SAN", 2) == 4;
    }
}
