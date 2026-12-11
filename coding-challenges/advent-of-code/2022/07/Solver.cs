namespace AoC2022;

public static class Day07
{
    public static long Solve(string input, int part)
    {
        var path = new List<string>();
        var sizes = new Dictionary<string, long> { ["/"] = 0 };
        var files = new HashSet<string>();
        foreach (var line in input.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        {
            if (line == "$ cd /") path.Clear();
            else if (line == "$ cd ..") path.RemoveAt(path.Count - 1);
            else if (line.StartsWith("$ cd ")) { path.Add(line[5..]); sizes.TryAdd("/" + string.Join('/', path), 0); }
            else if (line.StartsWith("dir ")) sizes.TryAdd("/" + string.Join('/', path.Append(line[4..])), 0);
            else if (char.IsDigit(line[0]))
            {
                var fields = line.Split(' ', 2);
                if (!files.Add(string.Join('/', path) + "/" + fields[1])) continue;
                for (int i = 0; i <= path.Count; i++)
                {
                    string key = "/" + string.Join('/', path.Take(i));
                    sizes[key] = sizes.GetValueOrDefault(key) + long.Parse(fields[0]);
                }
            }
            else if (line != "$ ls") throw new FormatException();
        }
        return part == 1 ? sizes.Values.Where(n => n <= 100000).Sum() : sizes.Values.Where(n => n >= sizes["/"] - 40000000).Min();
    }
}
