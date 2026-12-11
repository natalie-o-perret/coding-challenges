using System;
using System.Linq;
using System.Collections.Generic;
public static class Puzzle
{
    public static (int, int) Solve(string source, int threshold = 1000)
    {
        string text = source.Trim(); if (text.Length < 2 || text[0] != '^' || text[^1] != '$') throw new FormatException("Missing anchors");
        var graph = new Dictionary<(int, int), HashSet<(int, int)>>();
        void Edge((int, int) a, (int, int) b) { if (!graph.ContainsKey(a)) graph[a] = new(); graph[a].Add(b); }
        var current = new HashSet<(int, int)> { (0, 0) }; var stack = new Stack<(HashSet<(int, int)>, HashSet<(int, int)>)>();
        foreach (char c in text[1..^1])
        {
            if ("NESW".Contains(c))
            {
                var (dx, dy) = c switch { 'N' => (0, -1), 'S' => (0, 1), 'E' => (1, 0), _ => (-1, 0) };
                var next = new HashSet<(int, int)>(); foreach (var (x, y) in current) { var q = (x + dx, y + dy); Edge((x, y), q); Edge(q, (x, y)); next.Add(q); }
                current = next;
            }
            else if (c == '(') stack.Push((new(current), new()));
            else if (c == '|' && stack.Count > 0) { var (start, ends) = stack.Pop(); ends.UnionWith(current); stack.Push((start, ends)); current = new(start); }
            else if (c == ')' && stack.Count > 0) { var (_, ends) = stack.Pop(); current.UnionWith(ends); }
            else throw new FormatException("Invalid expression");
        }
        if (stack.Count > 0) throw new FormatException("Unclosed group");
        var distances = new Dictionary<(int, int), int> { { (0, 0), 0 } }; var queue = new Queue<(int, int)>(); queue.Enqueue((0, 0));
        while (queue.TryDequeue(out var p)) if (graph.TryGetValue(p, out var neighbours)) foreach (var q in neighbours) if (!distances.ContainsKey(q)) { distances[q] = distances[p] + 1; queue.Enqueue(q); }
        return (distances.Values.Max(), distances.Values.Count(d => d >= threshold));
    }
    public static void Check() { if (Solve("^(E|NNNN)SSSS$") != (5, 0) || Solve("^" + new string('E', 1001) + "$") != (1001, 2) || Solve("^WNE$").Item1 != 3 || Solve("^ENWWW(NEEE|SSE(EE|N))$").Item1 != 10 || Solve("^N(E|W)N$", 2) != (3, 4) || Solve("^N(E|)N$").Item1 != 3) throw new Exception("Self-check failed"); }
}
