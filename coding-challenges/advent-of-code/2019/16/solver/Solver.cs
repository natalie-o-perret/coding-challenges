public static class Solver
{
    public static int[] Parse(string text)
    {
        text = text.Trim(); if (text.Length == 0 || text.Any(c => c < '0' || c > '9')) throw new ArgumentException("Invalid signal");
        return text.Select(c => c - '0').ToArray();
    }
    public static string Transform(int[] digits, int repeats, int phases, int offset, int width = 8)
    {
        int size = digits.Length * repeats;
        if (repeats < 1 || phases < 0 || offset < 0 || offset + width > size) throw new ArgumentException("Invalid signal bounds");
        var values = Enumerable.Range(offset, size - offset).Select(i => digits[i % digits.Length]).ToArray();
        for (int phase = 0; phase < phases; phase++)
        {
            if (offset >= size / 2) { int sum = 0; for (int i = values.Length - 1; i >= 0; i--) { sum = (sum + values[i]) % 10; values[i] = sum; } }
            else
            {
                var prefix = new long[values.Length + 1]; for (int i = 0; i < values.Length; i++) prefix[i + 1] = prefix[i] + values[i];
                var next = new int[values.Length];
                for (int i = offset; i < size; i++)
                {
                    int step = i + 1; long sum = 0;
                    for (int start = i; start < size; start += 4 * step)
                    {
                        sum += prefix[Math.Min(size, start + step) - offset] - prefix[start - offset];
                        int negative = start + 2 * step;
                        if (negative < size) sum -= prefix[Math.Min(size, negative + step) - offset] - prefix[negative - offset];
                    }
                    next[i - offset] = (int)(Math.Abs(sum) % 10);
                }
                values = next;
            }
        }
        return string.Concat(values.Take(width));
    }
    public static string Solve(string text, int part)
    {
        var p = Parse(text); if (part == 1) return Transform(p, 1, 100, 0);
        if (p.Length < 7) throw new ArgumentException("Missing message offset");
        return Transform(p, 10000, 100, p.Take(7).Aggregate(0, (n, d) => 10 * n + d));
    }
    public static void SelfTest()
    {
        var p = Parse("12345678");
        if (Transform(p, 1, 4, 0) != "01029498" || Transform(p, 1, 1, 4, 4) != "6158" || Transform(p, 1, 4, 1, 7) != "1029498") throw new Exception("FFT assertion failed");
    }
}
