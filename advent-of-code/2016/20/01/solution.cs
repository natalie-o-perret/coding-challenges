using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static (long?, long) Solve(string source, long maximum)
{
    var ranges = new List<(long A, long B)>();
    foreach (var line in source.Split('\n').Select(x => x.Trim()).Where(x => x != ""))
    {
        var t = line.Split('-'); if (t.Length != 2) throw new ArgumentException("Invalid range");
        long a = long.Parse(t[0]), b = long.Parse(t[1]); if (a < 0 || a > b || b > maximum) throw new ArgumentException("Invalid bounds"); ranges.Add((a, b));
    }
    ranges.Add((maximum + 1, maximum + 1)); ranges.Sort();
    long cursor = 0, count = 0; long? first = null;
    foreach (var (a, b) in ranges) { if (a > cursor) { first ??= cursor; count += a - cursor; } cursor = Math.Max(cursor, b + 1); }
    return (first, count);
}
if (Solve("5-8\n0-2\n4-7", 9) != (3, 2) || Solve("0-4294967295", 4294967295) != (null, 0)) throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), 4294967295).Item1 ?? throw new Exception("No allowed address")}");
