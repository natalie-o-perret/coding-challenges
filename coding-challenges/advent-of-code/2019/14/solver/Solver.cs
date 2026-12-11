using System.Numerics;
using System.Text.RegularExpressions;

public static class Solver
{
    public record Reaction(BigInteger Amount, (string Name, BigInteger Count)[] Inputs);
    public static Dictionary<string, Reaction> Parse(string text)
    {
        (string, BigInteger) Chemical(string term)
        {
            var m = Regex.Match(term, @"^\s*([1-9]\d*) ([A-Z]+)\s*$");
            if (!m.Success) throw new ArgumentException("Invalid chemical");
            return (m.Groups[2].Value, BigInteger.Parse(m.Groups[1].Value));
        }
        var r = new Dictionary<string, Reaction>();
        foreach (var line in text.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        {
            var sides = line.Split(" => ");
            if (sides.Length != 2) throw new ArgumentException("Invalid reaction");
            var (name, amount) = Chemical(sides[1]);
            if (name == "ORE") throw new ArgumentException("ORE output");
            r.Add(name, new(amount, sides[0].Split(", ").Select(Chemical).ToArray()));
        }
        var done = new HashSet<string>();
        void Visit(string name, HashSet<string> active)
        {
            if (name == "ORE" || done.Contains(name)) return;
            if (active.Contains(name) || !r.ContainsKey(name)) throw new ArgumentException("Cyclic or missing reaction");
            active.Add(name);
            foreach (var (ingredient, _) in r[name].Inputs) Visit(ingredient, active);
            active.Remove(name); done.Add(name);
        }
        Visit("FUEL", []); return r;
    }
    public static BigInteger Ore(Dictionary<string, Reaction> r, BigInteger fuel)
    {
        if (fuel < 0) throw new ArgumentException("Negative fuel");
        var surplus = new Dictionary<string, BigInteger>();
        BigInteger Need(string name, BigInteger amount)
        {
            if (name == "ORE") return amount;
            var available = surplus.GetValueOrDefault(name);
            var used = BigInteger.Min(available, amount); amount -= used;
            var reaction = r[name]; var batches = (amount + reaction.Amount - 1) / reaction.Amount;
            surplus[name] = available - used + batches * reaction.Amount - amount;
            return reaction.Inputs.Aggregate(BigInteger.Zero, (sum, i) => sum + Need(i.Name, i.Count * batches));
        }
        return Need("FUEL", fuel);
    }
    public static BigInteger MaximumFuel(Dictionary<string, Reaction> r, BigInteger budget)
    {
        if (budget < 0) throw new ArgumentException("Negative budget");
        BigInteger low = 0, high = 1;
        while (Ore(r, high) <= budget) high *= 2;
        while (low + 1 < high) { var mid = (low + high) / 2; if (Ore(r, mid) <= budget) low = mid; else high = mid; }
        return low;
    }
    public static string Solve(string text, int part) { var r = Parse(text); return (part == 1 ? Ore(r, 1) : MaximumFuel(r, 1000000000000)).ToString(); }
    public static void SelfTest()
    {
        var r = Parse("10 ORE => 10 A\n1 ORE => 1 B\n7 A, 1 B => 1 C\n7 A, 1 C => 1 D\n7 A, 1 D => 1 E\n7 A, 1 E => 1 FUEL");
        var s = Parse("3 ORE => 2 A\n3 A => 1 FUEL");
        if (Ore(r, 1) != 31 || Ore(r, 2) != 62 || Ore(s, 2) != 9 || MaximumFuel(s, 9) != 2 || MaximumFuel(s, 0) != 0) throw new Exception("Reaction assertion failed");
    }
}
