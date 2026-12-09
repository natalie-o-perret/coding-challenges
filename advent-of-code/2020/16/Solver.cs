using System;
using System.Collections.Generic;
using System.Linq;
using System.Numerics;
using System.Text.RegularExpressions;

public static class Solver
{
    record Rule(string Name, BigInteger A, BigInteger B, BigInteger C, BigInteger D)
    {
        public bool Accept(BigInteger n) => (A <= n && n <= B) || (C <= n && n <= D);
    }

    public static BigInteger Solve(string source, int part)
    {
        var sections = source.Trim().Replace("\r\n", "\n").Split("\n\n");
        if (sections.Length != 3)
            throw new ArgumentException("Invalid sections");
        var rules = sections[0]
            .Split('\n')
            .Select(line =>
            {
                var m = Regex.Match(line, @"^([a-z ]+): ([0-9]+)-([0-9]+) or ([0-9]+)-([0-9]+)$");
                if (!m.Success)
                    throw new ArgumentException("Invalid rule");
                var r = new Rule(
                    m.Groups[1].Value,
                    BigInteger.Parse(m.Groups[2].Value),
                    BigInteger.Parse(m.Groups[3].Value),
                    BigInteger.Parse(m.Groups[4].Value),
                    BigInteger.Parse(m.Groups[5].Value)
                );
                if (r.A > r.B || r.C > r.D)
                    throw new ArgumentException("Invalid bounds");
                return r;
            })
            .ToArray();
        if (rules.Select(r => r.Name).Distinct().Count() != rules.Length)
            throw new ArgumentException("Duplicate rule");
        BigInteger[] Ticket(string line)
        {
            if (!Regex.IsMatch(line, @"^[0-9]+(,[0-9]+)*$"))
                throw new ArgumentException("Invalid ticket");
            var t = line.Split(',').Select(BigInteger.Parse).ToArray();
            if (t.Length != rules.Length)
                throw new ArgumentException("Width mismatch");
            return t;
        }
        var own = sections[1].Split('\n');
        var nearby = sections[2].Split('\n');
        if (own.Length != 2 || own[0] != "your ticket:" || nearby[0] != "nearby tickets:")
            throw new ArgumentException("Invalid headers");
        var mine = Ticket(own[1]);
        var tickets = nearby.Skip(1).Select(Ticket).ToArray();
        if (part == 1)
            return tickets
                .SelectMany(t => t)
                .Where(n => !rules.Any(r => r.Accept(n)))
                .Aggregate(BigInteger.Zero, (a, b) => a + b);
        var valid = tickets
            .Where(t => t.All(n => rules.Any(r => r.Accept(n))))
            .Append(mine)
            .ToArray();
        var candidates = Enumerable
            .Range(0, rules.Length)
            .Select(col =>
                Enumerable
                    .Range(0, rules.Length)
                    .Where(r => valid.All(t => rules[r].Accept(t[col])))
                    .ToArray()
            )
            .ToArray();
        var mapping = Enumerable.Repeat(-1, rules.Length).ToArray();
        var used = new bool[rules.Length];
        var solutions = new List<int[]>();
        void Search(int done)
        {
            if (solutions.Count > 1)
                return;
            if (done == rules.Length)
            {
                solutions.Add((int[])mapping.Clone());
                return;
            }
            int col = Enumerable
                .Range(0, rules.Length)
                .Where(c => mapping[c] < 0)
                .MinBy(c => candidates[c].Count(r => !used[r]));
            foreach (int r in candidates[col])
                if (!used[r])
                {
                    used[r] = true;
                    mapping[col] = r;
                    Search(done + 1);
                    mapping[col] = -1;
                    used[r] = false;
                }
        }
        Search(0);
        if (solutions.Count != 1)
            throw new ArgumentException("Impossible or ambiguous assignment");
        BigInteger answer = 1;
        for (int col = 0; col < rules.Length; col++)
            if (rules[solutions[0][col]].Name.StartsWith("departure", StringComparison.Ordinal))
                answer *= mine[col];
        return answer;
    }

    public static void Check()
    {
        const string s =
            "departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9";
        if (
            Solve(s, 1) != 0
            || Solve(s, 2) != 12
            || Solve(
                "class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12",
                1
            ) != 71
        )
            throw new Exception("Assertion failed");
        bool rejected = false;
        try
        {
            Solve(
                "a: 0-9 or 20-30\nb: 0-9 or 20-30\n\nyour ticket:\n1,2\n\nnearby tickets:\n3,4",
                2
            );
        }
        catch (ArgumentException)
        {
            rejected = true;
        }
        if (!rejected)
            throw new Exception("Ambiguous assignment accepted");
    }
}
