namespace AoC2022;

public static class Day06
{
    public static int Solve(string input, int part)
    {
        int size = part == 1 ? 4 : 14;
        input = input.Trim();
        for (int i = size; i <= input.Length; i++) if (input[(i - size)..i].Distinct().Count() == size) return i;
        throw new ArgumentException("No marker");
    }
}
