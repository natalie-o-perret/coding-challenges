using System.Text.RegularExpressions;
if (Solve("R8, R4, R4, R8", 2) != new[] { "8", "4" }[2 - 1]) throw new Exception("sample");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
static string Solve(string s, int part)
{

    int x = 0, y = 0, d = 0; int? first = null;
    var seen = new HashSet<(int, int)> { (0, 0) };
    foreach (var raw in s.Trim().Split(','))
    {
        var t = raw.Trim(); if (!Regex.IsMatch(t, @"^[LR][0-9]+$")) throw new FormatException("invalid turn");
        d = (d + (t[0] == 'R' ? 1 : 3)) % 4; var dx = new[] { 0, 1, 0, -1 }[d]; var dy = new[] { 1, 0, -1, 0 }[d];
        for (int i = 0, n = int.Parse(t[1..]); i < n; i++) { x += dx; y += dy; if (!seen.Add((x, y))) first ??= Math.Abs(x) + Math.Abs(y); }
    }
    return (part == 1 ? Math.Abs(x) + Math.Abs(y) : first ?? throw new InvalidOperationException("no repeated location")).ToString();

}
