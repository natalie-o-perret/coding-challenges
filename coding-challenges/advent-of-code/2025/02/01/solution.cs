using System.Diagnostics;
using System.Numerics;
using System.Text.RegularExpressions;

static int Mobius(int number)
{
    var sign = 1;
    for (var prime = 2; prime * prime <= number; prime++)
    {
        if (number % prime != 0) continue;
        number /= prime;
        sign = -sign;
        if (number % prime == 0) return 0;
    }
    return number > 1 ? -sign : sign;
}

static BigInteger InvalidSum(string source, bool anyRepeats)
{
    // shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
    var ranges = source.Trim().Split(',').Select(raw =>
    {
        var item = raw.Trim();
        if (!Regex.IsMatch(item, "^[1-9][0-9]{0,17}-[1-9][0-9]{0,17}$"))
            throw new FormatException("Expected positive ranges of at most 18 digits, without leading zeroes");
        var ends = item.Split('-').Select(long.Parse).ToArray();
        if (ends[0] > ends[1]) throw new FormatException("Reversed range");
        return (Low: ends[0], High: ends[1]);
    }).OrderBy(range => range.Low).ThenBy(range => range.High);
    var merged = new List<(long Low, long High)>();
    foreach (var range in ranges)
    {
        if (merged.Count > 0 && range.Low <= merged[^1].High + 1)
            merged[^1] = (merged[^1].Low, Math.Max(range.High, merged[^1].High));
        else merged.Add(range);
    }
    var powers = new long[19];
    powers[0] = 1;
    for (var i = 1; i < powers.Length; i++) powers[i] = powers[i - 1] * 10;
    BigInteger total = 0;
    foreach (var (low, high) in merged)
        for (var length = 2; length <= 18; length++)
            for (var width = 1; width <= length / 2; width++)
            {
                if (length % width != 0 || (!anyRepeats && length != 2 * width)) continue;
                // Mobius coefficients deduplicate IDs with several repeating periods.
                var coefficient = anyRepeats ? -Mobius(length / width) : 1;
                var factor = (powers[length] - 1) / (powers[width] - 1);
                var first = Math.Max(powers[width - 1], (low + factor - 1) / factor);
                var last = Math.Min(powers[width] - 1, high / factor);
                if (first <= last)
                    total += coefficient * (BigInteger)factor * (first + last) * (last - first + 1) / 2;
            }
    return total;
}

Debug.Assert(InvalidSum("1-120", false) == 495);
Debug.Assert(InvalidSum("1-120", true) == 606);
Debug.Assert(InvalidSum("11-22,22-33", true) == 66);
Debug.Assert(InvalidSum("121212-121212", false) == 0);
Debug.Assert(InvalidSum("121212-121212", true) == 121212);
Debug.Assert(InvalidSum("111111-111111", true) == 111111);
Debug.Assert(InvalidSum("10000-10005", true) == 0);
Debug.Assert(InvalidSum("999999999999999999-999999999999999999", true) == 999999999999999999);
Console.WriteLine($"C#: {InvalidSum(File.ReadAllText("../input.txt"), false)}");
