using System.Numerics;
using System.Text.RegularExpressions;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        var rules = new Dictionary<string, List<(string Colour, BigInteger Count)>>();
        foreach (var line in text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'))
        {
            var m = Regex.Match(line, @"^([a-z]+ [a-z]+) bags contain (.+)\.$");
            if (!m.Success || rules.ContainsKey(m.Groups[1].Value)) throw new FormatException("Invalid or duplicate rule");
            var children = new List<(string, BigInteger)>();
            if (m.Groups[2].Value != "no other bags")
                foreach (var item in m.Groups[2].Value.Split(", "))
                {
                    var c = Regex.Match(item, @"^([1-9][0-9]*) ([a-z]+ [a-z]+) bags?$");
                    if (!c.Success) throw new FormatException("Invalid contained bag");
                    children.Add((c.Groups[2].Value, BigInteger.Parse(c.Groups[1].Value)));
                }
            rules.Add(m.Groups[1].Value, children);
        }
        if (!rules.ContainsKey("shiny gold")) throw new FormatException("Missing shiny gold rule");
        var memo = new Dictionary<string, BigInteger>();
        var active = new HashSet<string>();
        BigInteger Visit(string colour)
        {
            if (memo.TryGetValue(colour, out var cached)) return cached;
            if (!active.Add(colour)) throw new FormatException("Cyclic rules");
            if (!rules.TryGetValue(colour, out var children)) throw new FormatException("Undefined colour");
            BigInteger total = 0;
            foreach (var (c, n) in children)
            {
                var value = Visit(c);
                if (part == 2) total += n * (1 + value);
                else if (c == "shiny gold" || value != 0) total = 1;
            }
            active.Remove(colour);
            return memo[colour] = total;
        }
        foreach (var c in rules.Keys) Visit(c);
        return part == 2 ? memo["shiny gold"] : memo.Where(p => p.Key != "shiny gold").Aggregate(BigInteger.Zero, (n, p) => n + p.Value);
    }
}
