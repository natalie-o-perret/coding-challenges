using System;
using System.IO;
using System.Linq;
using System.Numerics;

static int Solve(string source)
{
    var points = source.Split('\n').Where(s => !string.IsNullOrWhiteSpace(s))
        .Select(s => s.Split(',').Select(BigInteger.Parse).ToArray()).ToArray();
    if (points.Any(p => p.Length != 4)) throw new ArgumentException("Expected four coordinates");
    var parent = Enumerable.Range(0, points.Length).ToArray();
    int Root(int i) { while (parent[i] != i) { parent[i] = parent[parent[i]]; i = parent[i]; } return i; }
    for (int i = 0; i < points.Length; i++)
        for (int j = 0; j < i; j++)
            if (Enumerable.Range(0, 4).Aggregate(BigInteger.Zero, (d, k) => d + BigInteger.Abs(points[i][k] - points[j][k])) <= 3)
                parent[Root(i)] = Root(j);
    return Enumerable.Range(0, points.Length).Count(i => Root(i) == i);
}
if (Solve("0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0") != 2 || Solve("") != 0)
    throw new Exception("Constellation test");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
