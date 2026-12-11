namespace AoC2022;

public static class Day05
{
    public static string Solve(string input, int part)
    {
        var halves = input.Replace("\r", "").Split("\n\n", 2);
        var drawing = halves[0].Split('\n');
        int count = drawing[^1].Split(' ', StringSplitOptions.RemoveEmptyEntries).Length;
        var stacks = Enumerable.Range(0, count).Select(_ => new List<char>()).ToArray();
        foreach (var row in drawing[..^1].Reverse())
            for (int i = 0; i < count; i++) if (i * 4 + 1 < row.Length && row[i * 4 + 1] != ' ') stacks[i].Add(row[i * 4 + 1]);
        foreach (var line in halves[1].Split('\n', StringSplitOptions.RemoveEmptyEntries))
        {
            var words = line.Split(' ');
            int n = int.Parse(words[1]), from = int.Parse(words[3]) - 1, to = int.Parse(words[5]) - 1;
            var moved = stacks[from].GetRange(stacks[from].Count - n, n);
            stacks[from].RemoveRange(stacks[from].Count - n, n);
            if (part == 1) moved.Reverse();
            stacks[to].AddRange(moved);
        }
        return new string(stacks.Select(s => s.Last()).ToArray());
    }
}
