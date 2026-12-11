using System;
using System.IO;
using System.Collections.Generic;
using System.Text.RegularExpressions;
long Solve(string text, bool extra)
{
    var discs = new List<(long size, long pos)>();
    foreach (var line in text.Trim().Split('\n'))
    {
        var m = Regex.Match(line.Trim(), @"^Disc #(\d+) has (\d+) positions; at time=0, it is at position (\d+)\.$");
        if (!m.Success) throw new ArgumentException("Invalid disc");
        long i = long.Parse(m.Groups[1].Value), size = long.Parse(m.Groups[2].Value), pos = long.Parse(m.Groups[3].Value);
        if (i != discs.Count + 1 || size <= 0 || pos < 0 || pos >= size) throw new ArgumentException("Invalid disc");
        discs.Add((size, pos));
    }
    if (extra) discs.Add((11, 0));
    long time = 0, step = 1;
    long Gcd(long a, long b) { while (b != 0) (a, b) = (b, a % b); return a; }
    for (int i = 0; i < discs.Count; i++)
    {
        var (size, pos) = discs[i]; long divisor = Gcd(step, size);
        if ((time + i + 1 + pos) % divisor != 0) throw new ArgumentException("No solution");
        while ((time + i + 1 + pos) % size != 0) time = checked(time + step);
        step = checked(step / divisor * size);
    }
    return time;
}
const string sample = "Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1.";
if (Solve(sample, false) != 5 || Solve(sample, true) != 85) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), Path.GetFileName(Environment.CurrentDirectory) == "02")}");
