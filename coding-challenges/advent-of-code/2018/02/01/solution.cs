using System.Diagnostics;
using System.Numerics;

static BigInteger Solve(string source)
{
    BigInteger twos = 0, threes = 0;
    foreach (var identifier in source.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
    {
        if (identifier.Any(c => c < 'a' || c > 'z')) throw new FormatException("invalid ID");
        var counts = identifier.GroupBy(c => c).Select(g => g.Count()).ToHashSet();
        if (counts.Contains(2)) twos++;
        if (counts.Contains(3)) threes++;
    }
    return twos * threes;
}

Debug.Assert(Solve("abcdef bababc abbcde abcccd aabcdd abcdee ababab") == 12);
Debug.Assert(Solve("aaaa") == 0);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
