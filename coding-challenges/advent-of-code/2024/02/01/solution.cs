using System.Diagnostics;

static bool Safe(long[] row) => new[] { -1, 1 }.Any(sign => row.Zip(row.Skip(1)).All(p => (new System.Numerics.BigInteger(p.Second) - p.First) * sign is var d && d >= 1 && d <= 3));
static long Solve(string source, bool part2) => source.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l => l.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(long.Parse).ToArray()).Count(r => Safe(r) || part2 && Enumerable.Range(0, r.Length).Any(i => Safe(r.Where((_, j) => i != j).ToArray())));

Debug.Assert(Solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", false) == 2);
Debug.Assert(Solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", true) == 5);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
