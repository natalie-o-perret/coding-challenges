using System.Numerics;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        var ns = text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n').Select(s =>
        {
            if (s.Length == 0 || !s.All(c => c >= '0' && c <= '9')) throw new FormatException("Invalid expense");
            return BigInteger.Parse(s);
        }).ToArray();
        for (int i = 0; i < ns.Length; i++)
            for (int j = i + 1; j < ns.Length; j++)
            {
                if (part == 1 && ns[i] + ns[j] == 2020) return ns[i] * ns[j];
                if (part == 2)
                    for (int k = j + 1; k < ns.Length; k++)
                        if (ns[i] + ns[j] + ns[k] == 2020) return ns[i] * ns[j] * ns[k];
            }
        throw new InvalidOperationException("No expense combination");
    }
}
