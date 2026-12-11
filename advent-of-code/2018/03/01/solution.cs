using System.Diagnostics;
using System.Numerics;
using System.Text.RegularExpressions;

static BigInteger Solve(string source)
{
    var ids = new HashSet<BigInteger>();
    var claims = new List<(BigInteger X, BigInteger Y, BigInteger Right, BigInteger Bottom)>();
    foreach (var line in source.Split('\n').Where(l => !string.IsNullOrWhiteSpace(l)))
    {
        var m = Regex.Match(line, @"^\s*#([0-9]+) @ ([0-9]+),([0-9]+): ([0-9]+)x([0-9]+)\s*$");
        if (!m.Success) throw new FormatException("invalid claim");
        var v = Enumerable.Range(1, 5).Select(i => BigInteger.Parse(m.Groups[i].Value)).ToArray();
        if (v[3] == 0 || v[4] == 0 || !ids.Add(v[0])) throw new FormatException("empty or duplicate claim");
        claims.Add((v[1], v[2], v[1] + v[3], v[2] + v[4]));
    }
    var xs = claims.SelectMany(c => new[] { c.X, c.Right }).Distinct().Order().ToArray();
    var ys = claims.SelectMany(c => new[] { c.Y, c.Bottom }).Distinct().Order().ToArray();
    var xi = xs.Select((v, i) => (v, i)).ToDictionary(p => p.v, p => p.i);
    var yi = ys.Select((v, i) => (v, i)).ToDictionary(p => p.v, p => p.i);
    var grid = new int[xs.Length, ys.Length];
    foreach (var c in claims)
    {
        grid[xi[c.X], yi[c.Y]]++;
        grid[xi[c.Right], yi[c.Y]]--;
        grid[xi[c.X], yi[c.Bottom]]--;
        grid[xi[c.Right], yi[c.Bottom]]++;
    }
    BigInteger area = 0;
    for (int x = 0; x < xs.Length; x++)
        for (int y = 0; y < ys.Length; y++)
        {
            grid[x, y] = checked(grid[x, y] + (x > 0 ? grid[x - 1, y] : 0) + (y > 0 ? grid[x, y - 1] : 0) - (x > 0 && y > 0 ? grid[x - 1, y - 1] : 0));
            if (x + 1 < xs.Length && y + 1 < ys.Length && grid[x, y] > 1) area += (xs[x + 1] - xs[x]) * (ys[y + 1] - ys[y]);
        }
    return area;
}

Debug.Assert(Solve("#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2") == 4);
Debug.Assert(Solve("#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2") == 0);
Debug.Assert(Solve("#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2") == 2000000000);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
