using System.Numerics;
public static class Solver
{
    public static BigInteger Solve(string source, int steps)
    {
        string[] fields = source.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
        if (fields.Length == 0 || fields.Any(s => s.Any(c => c < '0' || c > '9'))) throw new ArgumentException("Invalid stones");
        var memo = new Dictionary<(BigInteger, int), BigInteger>();
        BigInteger Stones(BigInteger value, int n)
        {
            if (n == 0) return 1;
            if (memo.TryGetValue((value, n), out var cached)) return cached;
            string text = value.ToString();
            BigInteger answer = value == 0 ? Stones(1, n - 1)
                : text.Length % 2 == 0 ? Stones(BigInteger.Parse(text[..(text.Length / 2)]), n - 1) + Stones(BigInteger.Parse(text[(text.Length / 2)..]), n - 1)
                : Stones(value * 2024, n - 1);
            memo[(value, n)] = answer;
            return answer;
        }
        return fields.Aggregate(BigInteger.Zero, (sum, s) => sum + Stones(BigInteger.Parse(s), steps));
    }
}
