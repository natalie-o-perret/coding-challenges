using System.Diagnostics;

static bool Possible(System.Numerics.BigInteger target, System.Numerics.BigInteger[] ns, int count, bool concat)
{
    if (count == 1) return target == ns[0];
    var n = ns[count-1];
    if (target >= n && Possible(target-n,ns,count-1,concat)) return true;
    if (n.IsZero && target.IsZero) return true;
    if (!n.IsZero && target % n == 0 && Possible(target/n,ns,count-1,concat)) return true;
    var scale = System.Numerics.BigInteger.Pow(10,n.ToString().Length);
    return concat && target % scale == n && Possible(target/scale,ns,count-1,concat);
}
static long Solve(string source, bool part2)
{
    long total = 0;
    foreach (var line in source.Split('\n', StringSplitOptions.RemoveEmptyEntries))
    {
        var fields = line.Split(':');
        if (fields.Length != 2) throw new FormatException("Invalid equation");
        var target = System.Numerics.BigInteger.Parse(fields[0]);
        var ns = fields[1].Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries).Select(System.Numerics.BigInteger.Parse).ToArray();
        if (target.Sign < 0 || ns.Length == 0 || ns.Any(n => n.Sign < 0)) throw new FormatException("Invalid equation");
        if (Possible(target,ns,ns.Length,part2)) total = checked(total + (long)target);
    }
    return total;
}

Debug.Assert(Solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", false) == 30);
Debug.Assert(Solve("10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n", true) == 168);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
