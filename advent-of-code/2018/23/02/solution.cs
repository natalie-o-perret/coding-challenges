using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
using System.Text.RegularExpressions;
static long Distance(long[] p, long[] c, long size) => Enumerable.Range(0, 3).Sum(k => Math.Max(Math.Max(checked(c[k] - p[k]), 0), checked(p[k] - checked(c[k] + size - 1))));
static long Solve(string source)
{
    var bots = source.Split('\n').Where(s => !string.IsNullOrWhiteSpace(s)).Select(line =>
    {
        var m = Regex.Match(line.Trim(), @"^pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)$");
        if (!m.Success) throw new ArgumentException("Invalid bot");
        return Enumerable.Range(1, 4).Select(k => long.Parse(m.Groups[k].Value)).ToArray();
    }).ToArray();
    if (bots.Length == 0) throw new ArgumentException("No bots");
    var low = Enumerable.Range(0, 3).Select(k => bots.Min(b => checked(b[k] - b[3]))).ToArray();
    var span = Enumerable.Range(0, 3).Max(k => checked(bots.Max(b => checked(b[k] + b[3])) - low[k]));
    long size = 1;
    while (size <= span) size = checked(size * 2);
    var queue = new PriorityQueue<(long[] Corner, long Size), (int Count, long Distance, long Size)>();
    void Add(long[] c, long s) => queue.Enqueue((c, s), (-bots.Count(b => Distance(b, c, s) <= b[3]), Distance(new long[3], c, s), s));
    Add(low, size);
    while (queue.TryDequeue(out var cube, out var priority))
    {
        if (cube.Size == 1) return priority.Distance;
        long half = cube.Size / 2;
        foreach (long x in new long[] { 0, half }) foreach (long y in new long[] { 0, half }) foreach (long z in new long[] { 0, half })
            Add(new[] { checked(cube.Corner[0] + x), checked(cube.Corner[1] + y), checked(cube.Corner[2] + z) }, half);
    }
    throw new Exception("No point");
}
if (Solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") != 10 || Solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") != 2 || Solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") != 14) throw new Exception("Bot test");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
