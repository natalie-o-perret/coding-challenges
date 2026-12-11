using System;
using System.Collections.Generic;
using System.Linq;

public static class Solver
{
    public static long Solve(string source, int part)
    {
        var graph = new Dictionary<int, HashSet<int>>();
        void Add(int a, int b)
        {
            if (a < 0 || b < 0) throw new FormatException();
            if (!graph.ContainsKey(a)) graph[a] = new();
            graph[a].Add(b);
        }
        foreach (var line in source.Trim().Split('\n'))
        {
            var fields = line.Trim().Split(" <-> ");
            if (fields.Length != 2) throw new FormatException();
            int a = int.Parse(fields[0]);
            foreach (var text in fields[1].Split(", ")) { int b = int.Parse(text); Add(a, b); Add(b, a); }
        }
        if (!graph.ContainsKey(0)) throw new FormatException();
        var unseen = new HashSet<int>(graph.Keys);
        int groups = 0, zero = 0;
        while (unseen.Count > 0)
        {
            var seen = new HashSet<int>();
            var pending = new Stack<int>();
            pending.Push(unseen.First());
            while (pending.TryPop(out int node))
                if (seen.Add(node)) foreach (int neighbour in graph[node]) pending.Push(neighbour);
            if (seen.Contains(0)) zero = seen.Count;
            unseen.ExceptWith(seen);
            groups++;
        }
        return part == 1 ? zero : groups;
    }
}
