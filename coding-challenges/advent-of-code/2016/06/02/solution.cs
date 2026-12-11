using System.Text.RegularExpressions;
if (Solve("eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar", 2) != new[] { "easter", "advent" }[2 - 1]) throw new Exception("sample");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
static string Solve(string s, int part)
{

    var rows = s.Trim().Split('\n').Select(l => l.TrimEnd('\r')).ToArray(); if (rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length || r.Any(c => c < 'a' || c > 'z'))) throw new FormatException("invalid message");
    return new string(Enumerable.Range(0, rows[0].Length).Select(j => rows.Select(r => r[j]).GroupBy(c => c).OrderBy(g => part == 1 ? -g.Count() : g.Count()).ThenBy(g => g.Key).First().Key).ToArray());

}
