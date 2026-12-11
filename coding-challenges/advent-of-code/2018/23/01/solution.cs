using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
static long Solve(string source)
{
    var bots = source.Split('\n').Where(s => !string.IsNullOrWhiteSpace(s)).Select(line =>
    {
        var m = Regex.Match(line.Trim(), @"^pos=<(-?\d+),(-?\d+),(-?\d+)>, r=(\d+)$");
        if (!m.Success) throw new ArgumentException("Invalid bot");
        return Enumerable.Range(1, 4).Select(k => long.Parse(m.Groups[k].Value)).ToArray();
    }).ToArray();
    var best = bots.MaxBy(b => b[3]) ?? throw new ArgumentException("No bots");
    return bots.Count(b => Enumerable.Range(0, 3).Sum(k => checked(Math.Abs(checked(b[k] - best[k])))) <= best[3]);
}
if (Solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0") != 2 || Solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0") != 2 || Solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0") != 1) throw new Exception("Bot test");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
