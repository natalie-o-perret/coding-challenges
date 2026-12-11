using System.Numerics;
namespace AoC2022;

public static class Day25
{
    public static string Solve(string input, int part = 1)
    {
        BigInteger sum = 0;
        foreach (var line in input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        { BigInteger value = 0; foreach (char c in line) value = value * 5 + (c switch { '2' => 2, '1' => 1, '0' => 0, '-' => -1, '=' => -2, _ => throw new FormatException() }); sum += value; }
        if (sum == 0) return "0";
        var digits = new List<char>();
        while (sum != 0) { int r = (int)((sum % 5 + 5) % 5); int d = r > 2 ? r - 5 : r; digits.Add(d switch { -2 => '=', -1 => '-', _ => (char)('0' + d) }); sum = (sum - d) / 5; }
        digits.Reverse(); return new string(digits.ToArray());
    }
}
