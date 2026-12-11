using System;
public static class Solver
{
    public static (long Strongest, long Longest) Bridges(string source)
    {
        var lines = source.Split('\n', StringSplitOptions.RemoveEmptyEntries);
        var components = new (long A, long B)[lines.Length];
        for (int i = 0; i < lines.Length; i++)
        {
            var pair = lines[i].Trim().Split('/');
            if (pair.Length != 2) throw new FormatException("Invalid component");
            long a = long.Parse(pair[0]), b = long.Parse(pair[1]);
            if (a < 0 || b < 0) throw new FormatException("Negative port");
            components[i] = (a, b);
        }
        var used = new bool[components.Length];
        (long Strength, int Length, long LongStrength) Visit(long port)
        {
            long strongest = 0, longStrength = 0; int longest = 0;
            for (int i = 0; i < components.Length; i++)
            {
                var (a, b) = components[i];
                if (used[i] || (a != port && b != port)) continue;
                used[i] = true;
                var child = Visit(a == port ? b : a);
                used[i] = false;
                long strength = checked(a + b);
                strongest = Math.Max(strongest, checked(strength + child.Strength));
                long candidate = checked(strength + child.LongStrength);
                if (child.Length + 1 > longest || child.Length + 1 == longest && candidate > longStrength)
                {
                    longest = child.Length + 1; longStrength = candidate;
                }
            }
            return (strongest, longest, longStrength);
        }
        var result = Visit(0); return (result.Strength, result.LongStrength);
    }
}
