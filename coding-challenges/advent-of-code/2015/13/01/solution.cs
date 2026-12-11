using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

long Maximum(long[,] weights)
{
    int count = weights.GetLength(0);
    int[] order = Enumerable.Range(0, count).ToArray();
    long Search(int depth)
    {
        if (depth == count)
        {
            long score = 0;
            for (int i = 0; i < count; i++)
            {
                int a = order[i],
                    b = order[(i + 1) % count];
                score += weights[a, b] + weights[b, a];
            }
            return score;
        }
        long best = long.MinValue;
        for (int i = depth; i < count; i++)
        {
            (order[depth], order[i]) = (order[i], order[depth]);
            best = Math.Max(best, Search(depth + 1));
            (order[depth], order[i]) = (order[i], order[depth]);
        }
        return best;
    }
    return Search(1);
}

long Solve(string source, bool includeSelf)
{
    var edges = new Dictionary<(string, string), long>();
    var guests = new SortedSet<string>();
    foreach (
        string line in source.Split('\n').Select(line => line.Trim()).Where(line => line.Length > 0)
    )
    {
        var m = Regex.Match(
            line,
            @"^([A-Za-z]+) would (gain|lose) ([0-9]+) happiness units by sitting next to ([A-Za-z]+)\.$"
        );
        if (!m.Success)
            throw new FormatException($"Invalid happiness statement: {line}");
        string a = m.Groups[1].Value,
            b = m.Groups[4].Value;
        if (a == b)
            throw new FormatException("Self happiness statement");
        long amount = long.Parse(m.Groups[3].Value);
        edges.Add((a, b), m.Groups[2].Value == "gain" ? amount : -amount);
        guests.Add(a);
        guests.Add(b);
    }
    string[] names = guests.ToArray();
    if (names.Length < 2)
        throw new FormatException("Expected at least two guests");
    int count = names.Length + (includeSelf ? 1 : 0);
    var weights = new long[count, count];
    for (int a = 0; a < names.Length; a++)
    for (int b = 0; b < names.Length; b++)
        if (a != b)
            weights[a, b] = edges[(names[a], names[b])];
    return Maximum(weights);
}

const string sample = """
Alice would gain 54 happiness units by sitting next to Bob.
Alice would lose 79 happiness units by sitting next to Carol.
Alice would lose 2 happiness units by sitting next to David.
Bob would gain 83 happiness units by sitting next to Alice.
Bob would lose 7 happiness units by sitting next to Carol.
Bob would lose 63 happiness units by sitting next to David.
Carol would lose 62 happiness units by sitting next to Alice.
Carol would gain 60 happiness units by sitting next to Bob.
Carol would gain 55 happiness units by sitting next to David.
David would gain 46 happiness units by sitting next to Alice.
David would lose 7 happiness units by sitting next to Bob.
David would gain 41 happiness units by sitting next to Carol.
""";
Debug.Assert(Solve(sample, false) == 330);
Debug.Assert(Solve(sample, true) == 286);
Debug.Assert(
    Maximum(
        new long[,]
        {
            { 0, -1, -1 },
            { -1, 0, -1 },
            { -1, -1, 0 },
        }
    ) == -6
);

Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
