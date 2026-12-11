namespace AoC2022;

public static class Day02
{
    public static int Solve(string input, int part) => input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Sum(line =>
    {
        int a = line[0] - 'A', b = line[2] - 'X';
        if (a is < 0 or > 2 || b is < 0 or > 2) throw new FormatException();
        int move = part == 1 ? b : (a + b + 2) % 3;
        return move + 1 + ((move - a + 4) % 3) * 3;
    });
}
