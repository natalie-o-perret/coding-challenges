using System;
using System.IO;
using System.Collections.Generic;
using System.Numerics;
int Solve(long favourite, int tx, int ty, bool reachable)
{
    if (favourite < 0) throw new ArgumentException("Negative favourite number");
    var queue = new Queue<(int x, int y, int d)>();
    var seen = new HashSet<(int, int)> { (1, 1) };
    queue.Enqueue((1, 1, 0));
    while (queue.TryDequeue(out var state))
    {
        var (x, y, d) = state;
        if (!reachable && x == tx && y == ty) return d;
        if (reachable && d == 50) continue;
        foreach (var (nx, ny) in new[] { (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1) })
        {
            if (nx < 0 || ny < 0 || seen.Contains((nx, ny))) continue;
            ulong n = checked((ulong)((long)nx * nx + 3L * nx + 2L * nx * ny + ny + (long)ny * ny + favourite));
            if (BitOperations.PopCount(n) % 2 == 0) { seen.Add((nx, ny)); queue.Enqueue((nx, ny, d + 1)); }
        }
    }
    return reachable ? seen.Count : throw new ArgumentException("Unreachable target");
}
if (Solve(10, 7, 4, false) != 11 || Solve(10, 7, 4, true) != 151) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(long.Parse(File.ReadAllText("../input.txt").Trim()), 31, 39, Path.GetFileName(Environment.CurrentDirectory) == "02")}");
