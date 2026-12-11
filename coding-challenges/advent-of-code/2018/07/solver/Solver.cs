using System.Text.RegularExpressions;

public static class Steps
{
    public static (string Order, ulong Time) Solve(
        string source,
        int workers = 1,
        ulong duration = 0
    )
    {
        if (workers < 1)
            throw new ArgumentException("No workers");
        var edges = new SortedDictionary<char, HashSet<char>>();
        using var reader = new StringReader(source);
        for (string line; (line = reader.ReadLine()) != null; )
        {
            var m = Regex.Match(
                line,
                @"^Step ([A-Z]) must be finished before step ([A-Z]) can begin\.$"
            );
            if (!m.Success)
                throw new FormatException("Invalid dependency");
            char a = m.Groups[1].Value[0],
                b = m.Groups[2].Value[0];
            if (!edges.ContainsKey(a))
                edges[a] = new();
            if (!edges.ContainsKey(b))
                edges[b] = new();
            edges[b].Add(a);
        }
        var done = new HashSet<char>();
        var active = new Dictionary<char, ulong>();
        string order = "";
        ulong time = 0;
        while (done.Count < edges.Count)
        {
            foreach (var (n, deps) in edges)
                if (
                    active.Count < workers
                    && !done.Contains(n)
                    && !active.ContainsKey(n)
                    && deps.IsSubsetOf(done)
                )
                    active[n] = checked(time + duration + (ulong)(n - 'A' + 1));
            if (active.Count == 0)
                throw new FormatException("Dependency cycle");
            time = active.Values.Min();
            foreach (var n in active.Keys.Where(n => active[n] == time).Order().ToArray())
            {
                active.Remove(n);
                done.Add(n);
                order += n;
            }
        }
        return (order, time);
    }

    public static void Checks()
    {
        var sample = string.Join(
            "\n",
            new[] { "CA", "CF", "AB", "AD", "BE", "DE", "FE" }.Select(s =>
                $"Step {s[0]} must be finished before step {s[1]} can begin."
            )
        );
        if (Solve(sample).Order != "CABDFE" || Solve(sample, 2, 0).Time != 15)
            throw new Exception("Sample assertion");
        var simultaneous =
            "Step A must be finished before step D can begin.\nStep B must be finished before step C can begin.\nStep D must be finished before step E can begin.\nStep C must be finished before step E can begin.";
        if (Solve(simultaneous, 2, 0).Time != 10)
            throw new Exception("Simultaneous completion assertion");
        try
        {
            Solve("Step A must be finished before step A can begin.");
            throw new Exception("Cycle accepted");
        }
        catch (FormatException) { }
    }
}
