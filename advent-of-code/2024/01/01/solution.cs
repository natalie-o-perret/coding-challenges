using System.Diagnostics;

static long Solve(string source, bool part2)
{
    var rows = source.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l => l.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(long.Parse).ToArray()).ToArray();
    if (rows.Any(r => r.Length != 2)) throw new FormatException("Expected two columns");
    var a = rows.Select(r => r[0]).Order().ToArray();
    var b = rows.Select(r => r[1]).Order().ToArray();
    var counts = b.GroupBy(n => n).ToDictionary(g => g.Key, g => (long)g.Count());
    return part2 ? a.Sum(n => checked(n * counts.GetValueOrDefault(n))) : a.Zip(b).Sum(p => checked(Math.Abs(checked(p.First - p.Second))));
}

Debug.Assert(Solve("1 3\n2 2\n3 3\n", false) == 2);
Debug.Assert(Solve("1 3\n2 2\n3 3\n", true) == 8);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
