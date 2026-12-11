namespace AoC2022;

public static class Day03
{
    public static int Solve(string input, int part)
    {
        var lines = input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        var groups = part == 1 ? lines.Select(l => new[] { l[..(l.Length / 2)], l[(l.Length / 2)..] }) : lines.Chunk(3);
        return groups.Sum(g => { char c = g.Select(s => s.ToHashSet()).Aggregate((a, b) => { a.IntersectWith(b); return a; }).Single(); return c is >= 'a' and <= 'z' ? c - 'a' + 1 : c is >= 'A' and <= 'Z' ? c - 'A' + 27 : throw new FormatException(); });
    }
}
