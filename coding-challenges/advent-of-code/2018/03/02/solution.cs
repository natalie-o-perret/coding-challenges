using System.Diagnostics;
using System.Numerics;
using System.Text.RegularExpressions;

static BigInteger Solve(string source)
{
    var ids = new HashSet<BigInteger>();
    var claims = new List<(BigInteger Id, BigInteger X, BigInteger Y, BigInteger Right, BigInteger Bottom)>();
    foreach (var line in source.Split('\n').Where(l => !string.IsNullOrWhiteSpace(l)))
    {
        var m = Regex.Match(line, @"^\s*#([0-9]+) @ ([0-9]+),([0-9]+): ([0-9]+)x([0-9]+)\s*$");
        if (!m.Success) throw new FormatException("invalid claim");
        var v = Enumerable.Range(1, 5).Select(i => BigInteger.Parse(m.Groups[i].Value)).ToArray();
        if (v[3] == 0 || v[4] == 0 || !ids.Add(v[0])) throw new FormatException("empty or duplicate claim");
        claims.Add((v[0], v[1], v[2], v[1] + v[3], v[2] + v[4]));
    }
    var overlapping = new HashSet<BigInteger>();
    for (int i = 0; i < claims.Count; i++)
        for (int j = 0; j < i; j++)
        {
            var a = claims[i]; var b = claims[j];
            if (a.X < b.Right && b.X < a.Right && a.Y < b.Bottom && b.Y < a.Bottom) { overlapping.Add(a.Id); overlapping.Add(b.Id); }
        }
    var intact = claims.Where(c => !overlapping.Contains(c.Id)).ToArray();
    if (intact.Length != 1) throw new InvalidOperationException("expected exactly one intact claim");
    return intact[0].Id;
}

Debug.Assert(Solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2") == 3);
Debug.Assert(Solve("#42 @ 999999999,0: 2x2") == 42);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
