public static class Solver
{
    public static string Solve(string text, int part)
    {
        var g = new Dictionary<string, HashSet<string>>();
        foreach (var line in text.Trim().Replace("\r", "").Split('\n'))
        {
            var e = line.Split('-'); if (e.Length != 2 || e[0] == "" || e[1] == "" || e[0] == e[1]) throw new FormatException("Invalid edge");
            foreach (var (a, b) in new[] { (e[0], e[1]), (e[1], e[0]) }) { if (!g.ContainsKey(a)) g[a] = new(); g[a].Add(b); }
        }
        var nodes = g.Keys.Order(StringComparer.Ordinal).ToArray(); int count = 0;
        if (part == 1)
        {
            for (int i = 0; i < nodes.Length; i++) for (int j = i + 1; j < nodes.Length; j++) for (int k = j + 1; k < nodes.Length; k++)
            {
                var a = nodes[i]; var b = nodes[j]; var c = nodes[k]; if (g[a].Contains(b) && g[a].Contains(c) && g[b].Contains(c) && (a.StartsWith('t') || b.StartsWith('t') || c.StartsWith('t'))) count++;
            }
            return count.ToString();
        }
        string[] best = [];
        void Search(string[] clique, string[] candidates)
        {
            if (clique.Length > best.Length || (clique.Length == best.Length && string.CompareOrdinal(string.Join(',', clique), string.Join(',', best)) < 0)) best = clique;
            for (int i = 0; i < candidates.Length; i++) { if (clique.Length + candidates.Length - i < best.Length) break; var v = candidates[i]; Search([.. clique, v], candidates[(i + 1)..].Where(g[v].Contains).ToArray()); }
        }
        Search([], nodes); return string.Join(',', best);
    }
}
