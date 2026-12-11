using System;
using System.Collections.Generic;
using System.Text.RegularExpressions;
public static class Puzzle
{
    public static (int, int) Solve(string source, bool riskOnly = false)
    {
        var m = Regex.Match(source.Trim(), @"^depth: (\d+)\s+target: (\d+),(\d+)$"); if (!m.Success) throw new FormatException("Invalid cave");
        int depth = int.Parse(m.Groups[1].Value), tx = int.Parse(m.Groups[2].Value), ty = int.Parse(m.Groups[3].Value);
        var erosion = new Dictionary<(int, int), int>();
        int Erode(int x, int y) { if (erosion.TryGetValue((x, y), out int value)) return value; long geo = (x == 0 && y == 0) || (x == tx && y == ty) ? 0 : y == 0 ? (long)x * 16807 : x == 0 ? (long)y * 48271 : (long)Erode(x - 1, y) * Erode(x, y - 1); return erosion[(x, y)] = (int)((geo + depth) % 20183); }
        int Region(int x, int y) => Erode(x, y) % 3;
        int risk = 0; for (int y = 0; y <= ty; y++) for (int x = 0; x <= tx; x++) risk += Region(x, y);
        if (riskOnly) return (risk, 0);
        if (Region(0, 0) == 1) throw new FormatException("Torch forbidden at endpoint");
        var distances = new Dictionary<(int, int, int), int> { { (0, 0, 1), 0 } }; var queue = new PriorityQueue<(int, int, int), int>(); queue.Enqueue((0, 0, 1), 0);
        while (queue.TryDequeue(out var p, out int time))
        {
            if (distances[p] != time) continue; var (x, y, tool) = p; if (p == (tx, ty, 1)) return (risk, time);
            void Offer((int, int, int) q, int cost) { int value = checked(time + cost); if (!distances.TryGetValue(q, out int old) || value < old) { distances[q] = value; queue.Enqueue(q, value); } }
            Offer((x, y, 3 - Region(x, y) - tool), 7);
            foreach (var (nx, ny) in new[] { (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1) }) if (nx >= 0 && ny >= 0 && Region(nx, ny) != tool) Offer((nx, ny, tool), 1);
        }
        throw new Exception("Unreachable target");
    }
    public static void Check() { if (Solve("depth: 1\ntarget: 0,0", true).Item1 != 1 || Solve("depth: 27\ntarget: 2,5") != (11, 9) || Solve("depth: 510\ntarget: 10,10") != (114, 45) || Solve("depth: 0\ntarget: 0,0") != (0, 0) || Solve("depth: 2\ntarget: 1,1") != (6, 2)) throw new Exception("Self-check failed"); }
}
