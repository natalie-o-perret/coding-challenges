using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
using System.Text.RegularExpressions;

static long Solve(string source, bool transfer)
{
    var nodes = new List<(int X, int Y, long Size, long Used)>();
    foreach (string raw in source.Split('\n'))
    {
        string line = raw.Trim(); if (line == "" || line.StartsWith("root@") || line.StartsWith("Filesystem")) continue;
        var m = Regex.Match(line, @"^/dev/grid/node-x(\d+)-y(\d+)\s+(\d+)T\s+(\d+)T\s+(\d+)T\s+(\d+)%$");
        if (!m.Success) throw new ArgumentException("Invalid node");
        int x = int.Parse(m.Groups[1].Value), y = int.Parse(m.Groups[2].Value); long size = long.Parse(m.Groups[3].Value), used = long.Parse(m.Groups[4].Value), avail = long.Parse(m.Groups[5].Value), percent = long.Parse(m.Groups[6].Value);
        if (size <= 0 || used > size || avail != size - used || percent > 100 || nodes.Any(n => n.X == x && n.Y == y)) throw new ArgumentException("Invalid capacity or duplicate node"); nodes.Add((x, y, size, used));
    }
    int n = nodes.Count, target = nodes.FindIndex(v => v.X == 0 && v.Y == 0);
    if (n == 0 || target < 0) throw new ArgumentException("Missing origin");
    long[] sizes = nodes.Select(v => v.Size).ToArray(), initial = nodes.Select(v => v.Used).ToArray();
    if (!transfer) { long pairs = 0; for (int a = 0; a < n; a++) for (int b = 0; b < n; b++) if (a != b && initial[a] > 0 && initial[a] <= sizes[b] - initial[b]) pairs++; return pairs; }
    int goal = Enumerable.Range(0, n).Where(i => nodes[i].Y == 0).MaxBy(i => nodes[i].X);
    if (initial[goal] == 0) throw new ArgumentException("Empty goal node");
    int[][] adj = Enumerable.Range(0, n).Select(a => Enumerable.Range(0, n).Where(b => Math.Abs((long)nodes[a].X - nodes[b].X) + Math.Abs((long)nodes[a].Y - nodes[b].Y) == 1).ToArray()).ToArray();
    long floor = sizes.Min(); bool[] open = initial.Select(u => u <= floor).ToArray(); int[] empties = Enumerable.Range(0, n).Where(i => initial[i] == 0).ToArray();
    long[] positive = Enumerable.Range(0, n).Where(i => open[i] && initial[i] > 0).Select(i => initial[i]).Order().ToArray();
    long maxSize = Enumerable.Range(0, n).Where(i => open[i]).Select(i => sizes[i]).DefaultIfEmpty(0).Max();
    bool fast = empties.Length == 1 && open[goal] && open[target] && positive.Length > 0
     && (positive.Length < 2 || positive[0] > maxSize - positive[1])
     && Enumerable.Range(0, n).Where(i => !open[i]).All(w => initial[w] > maxSize && sizes[w] - initial[w] < positive[0] && adj[w].Where(v => !open[v]).All(v => initial[w] > sizes[v] - initial[v]));
    if (fast)
    {
        var q = new Queue<(int Hole, int Goal, int D)>(); var seen = new HashSet<(int, int)>(); q.Enqueue((empties[0], goal, 0)); seen.Add((empties[0], goal));
        while (q.TryDequeue(out var s)) { if (s.Goal == target) return s.D; foreach (int a in adj[s.Hole]) if (open[a]) { int g = a == s.Goal ? s.Hole : s.Goal; if (seen.Add((a, g))) q.Enqueue((a, g, s.D + 1)); } }
    }
    else
    {
        static string Key(long[] u, int g) => g + ":" + string.Join(',', u);
        var q = new Queue<(long[] Used, int Goal, int D)>(); var seen = new HashSet<string> { Key(initial, goal) }; q.Enqueue((initial, goal, 0));
        while (q.TryDequeue(out var s))
        {
            if (s.Goal == target) return s.D; for (int a = 0; a < n; a++) if (s.Used[a] > 0) foreach (int b in adj[a]) if (s.Used[a] <= sizes[b] - s.Used[b])
            {
                var u = (long[])s.Used.Clone(); u[b] += u[a]; u[a] = 0; int g = a == s.Goal ? b : s.Goal; if (seen.Add(Key(u, g))) q.Enqueue((u, g, s.D + 1));
            }
        }
    }
    throw new Exception("Goal data cannot reach origin");
}
string sample = "/dev/grid/node-x0-y0 10T 0T 10T 0%\n/dev/grid/node-x1-y0 10T 6T 4T 60%";
if (Solve(sample, false) != 1 || Solve(sample, true) != 1 || Solve("/dev/grid/node-x0-y0 10T 3T 7T 30%\n/dev/grid/node-x1-y0 10T 6T 4T 60%", true) != 1) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
