#:project ../../common/Aoc2017.csproj
using System;
using System.IO;
using System.Linq;

static int Solve(string source)
{
    var lengths = source.TrimEnd('\r', '\n').Split(',').Select(int.Parse).ToArray();
    if (lengths.Any(n => n < 0 || n > 256)) throw new FormatException();
    var ring = Knot.Sparse(lengths);
    return ring[0] * ring[1];
}
if (!Knot.Sparse(new[] { 3, 4, 1, 5 }, 5).Take(2).SequenceEqual(new[] { 3, 4 }) || Solve("1,2,3") != 0) throw new Exception("self-check");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
