using System.Text.RegularExpressions;
if (Solve("101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603", 1) != new[] { "3", "6" }[1 - 1]) throw new Exception("sample");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 1));
static string Solve(string s, int part)
{

    var rows = s.Trim().Split('\n').Select(l => l.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(long.Parse).ToArray()).ToArray();
    if (rows.Any(r => r.Length != 3 || r.Any(n => n <= 0))) throw new FormatException("invalid row");
    if (part == 2) { if (rows.Length % 3 != 0) throw new FormatException("incomplete group"); rows = Enumerable.Range(0, rows.Length / 3).SelectMany(i => Enumerable.Range(0, 3).Select(j => new[] { rows[3 * i][j], rows[3 * i + 1][j], rows[3 * i + 2][j] })).ToArray(); }
    return rows.Count(r => { Array.Sort(r); return r[0] > r[2] - r[1]; }).ToString();

}
