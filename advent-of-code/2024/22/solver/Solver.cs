public static class Solver
{
    public static ulong Step(ulong n) { n = (n ^ (n << 6)) & 16777215; n = (n ^ (n >> 5)) & 16777215; return (n ^ (n << 11)) & 16777215; }
    public static ulong Solve(string text, int part)
    {
        var totals = new ulong[130321]; ulong sum = 0;
        foreach (var token in text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries))
        {
            ulong n = ulong.Parse(token); int prev = (int)(n % 10), key = 0; var seen = new bool[130321];
            for (int i = 0; i < 2000; i++)
            {
                n = Step(n); int price = (int)(n % 10); key = (key % 6859) * 19 + price - prev + 9; prev = price;
                if (i >= 3 && !seen[key]) { seen[key] = true; totals[key] = checked(totals[key] + (ulong)price); }
            }
            sum = checked(sum + n);
        }
        return part == 1 ? sum : totals.Max();
    }
}
