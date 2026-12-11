using System.Numerics;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        var seats = new HashSet<int>();
        foreach (var line in text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'))
        {
            if (line.Length != 10) throw new FormatException("Invalid boarding pass");
            int id = 0;
            for (int i = 0; i < 10; i++)
            {
                char c = line[i];
                if (i < 7 ? c != 'F' && c != 'B' : c != 'L' && c != 'R') throw new FormatException("Invalid boarding character");
                id = id * 2 + (c == 'B' || c == 'R' ? 1 : 0);
            }
            if (!seats.Add(id)) throw new FormatException("Duplicate seat");
        }
        if (part == 1) return seats.Max();
        return Enumerable.Range(seats.Min() + 1, seats.Max() - seats.Min() - 1).Where(n => !seats.Contains(n) && seats.Contains(n - 1) && seats.Contains(n + 1)).Single();
    }
}
