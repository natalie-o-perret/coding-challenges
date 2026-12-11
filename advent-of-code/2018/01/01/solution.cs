using System.Diagnostics;
using System.Numerics;

static BigInteger Solve(string source)
{
    var values = source.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(BigInteger.Parse).ToArray();
    if (values.Length == 0) throw new FormatException("empty frequency list");
    return values.Aggregate(BigInteger.Zero, (a, b) => a + b);
}

Debug.Assert(Solve("+1\n-2\n+3\n+1") == 3);
Debug.Assert(Solve("-4\n+4") == 0);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
