using System;
using System.Linq;
public static class Puzzle
{
    public static bool Valid(int number, int part)
    {
        var digits = number.ToString();
        if (digits.Length != 6) return false;
        bool pair = false;
        for (int i = 0; i < digits.Length;)
        {
            if (i > 0 && digits[i] < digits[i - 1]) return false;
            int j = i + 1;
            while (j < digits.Length && digits[j] == digits[i]) j++;
            if (part == 1 ? j - i >= 2 : j - i == 2) pair = true;
            i = j;
        }
        return pair;
    }
    public static long Solve(string text, int part)
    {
        var bounds = text.Trim().Split('-').Select(int.Parse).ToArray();
        if (bounds.Length != 2 || bounds[0] < 100000 || bounds[1] > 999999 || bounds[0] > bounds[1]) throw new ArgumentException("invalid range");
        return Enumerable.Range(bounds[0], bounds[1] - bounds[0] + 1).Count(n => Valid(n, part));
    }
    public static bool Check() => Valid(111111, 1) && !Valid(223450, 1) && !Valid(123789, 1) && !Valid(111111, 2) && Valid(112233, 2) && Valid(111122, 2) && !Valid(123444, 2);
}
