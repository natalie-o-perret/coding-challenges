using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
public static class Solver
{
    static string[] Pattern(string text)
    {
        var rows = text.Split('/'); int n = rows.Length;
        if (n < 2 || n > 4 || rows.Any(row => row.Length != n || row.Any(c => c != '.' && c != '#'))) throw new FormatException("Invalid pattern"); return rows;
    }
    public static long CountPixels(string source, int iterations)
    {
        if (iterations < 0) throw new ArgumentOutOfRangeException();
        var rules = new Dictionary<string, string[]>();
        foreach (var line in source.Split('\n', StringSplitOptions.RemoveEmptyEntries))
        {
            var pair = line.Trim().Split(" => "); if (pair.Length != 2) throw new FormatException("Invalid rule");
            var rows = Pattern(pair[0]); var output = Pattern(pair[1]); int n = rows.Length;
            if (n > 3 || output.Length != n + 1) throw new FormatException("Invalid rule size");
            for (int i = 0; i < 4; i++)
            {
                foreach (var variant in new[] { rows, rows.Select(row => new string(row.Reverse().ToArray())).ToArray() })
                {
                    string key = string.Join('/', variant);
                    if (rules.TryGetValue(key, out var previous) && !previous.SequenceEqual(output)) throw new FormatException("Conflicting symmetric rules");
                    rules[key] = output;
                }
                rows = Enumerable.Range(0, n).Select(y => new string(Enumerable.Range(0, n).Select(x => rows[n - 1 - x][y]).ToArray())).ToArray();
            }
        }
        string[] Enhance(string[] rows)
        {
            int n = rows.Length, b = n % 2 == 0 ? 2 : 3; var output = Enumerable.Range(0, n / b * (b + 1)).Select(_ => new StringBuilder()).ToArray();
            for (int y = 0; y < n; y += b) for (int x = 0; x < n; x += b)
            {
                string key = string.Join('/', rows.Skip(y).Take(b).Select(row => row.Substring(x, b)));
                if (!rules.TryGetValue(key, out var replacement)) throw new FormatException("Missing rule");
                for (int dy = 0; dy <= b; dy++) output[y / b * (b + 1) + dy].Append(replacement[dy]);
            }
            return output.Select(row => row.ToString()).ToArray();
        }
        var cache = new Dictionary<(string, int), long>();
        long Visit(string[] rows, int remaining)
        {
            var key = (string.Join('/', rows), remaining); if (cache.TryGetValue(key, out long answer)) return answer;
            for (int i = 0; i < Math.Min(remaining, 3); i++) rows = Enhance(rows);
            if (remaining <= 3) answer = rows.Sum(row => (long)row.Count(c => c == '#'));
            else for (int y = 0; y < 9; y += 3) for (int x = 0; x < 9; x += 3) answer += Visit(rows.Skip(y).Take(3).Select(row => row.Substring(x, 3)).ToArray(), remaining - 3);
            cache[key] = answer; return answer;
        }
        return Visit(new[] { ".#.", "..#", "###" }, iterations);
    }
}
