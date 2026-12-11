using System;
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;

int Solve(string source, bool ranged = false)
{
    var target = new Dictionary<string, int>
    {
        ["children"] = 3,
        ["cats"] = 7,
        ["samoyeds"] = 2,
        ["pomeranians"] = 3,
        ["akitas"] = 0,
        ["vizslas"] = 0,
        ["goldfish"] = 5,
        ["trees"] = 3,
        ["cars"] = 2,
        ["perfumes"] = 1,
    };
    var matches = new List<int>();
    foreach (var raw in source.Split('\n'))
    {
        var line = raw.Trim();
        if (line.Length == 0)
            continue;
        var m = Regex.Match(line, @"^Sue ([0-9]+): (.+)$");
        if (!m.Success)
            throw new FormatException("Invalid Sue");
        var seen = new HashSet<string>();
        bool matchesSue = true;
        foreach (var field in m.Groups[2].Value.Split(", "))
        {
            var p = Regex.Match(field, @"^([a-z]+): ([0-9]+)$");
            string key = p.Groups[1].Value;
            if (!p.Success || !target.TryGetValue(key, out int expected) || !seen.Add(key))
                throw new FormatException("Invalid property");
            int value = int.Parse(p.Groups[2].Value);
            bool valid =
                ranged && (key == "cats" || key == "trees") ? value > expected
                : ranged && (key == "pomeranians" || key == "goldfish") ? value < expected
                : value == expected;
            matchesSue &= valid;
        }
        if (matchesSue)
            matches.Add(int.Parse(m.Groups[1].Value));
    }
    if (matches.Count != 1)
        throw new FormatException("Expected exactly one matching Sue");
    return matches[0];
}

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Self-check failed");
}

string sample =
    "Sue 1: cats: 7, trees: 3, pomeranians: 3\nSue 2: cats: 8, trees: 4, pomeranians: 2";
Check(Solve(sample) == 1);
Check(Solve(sample, true) == 2);
Check(Solve("Sue 9: cars: 2") == 9);
foreach (
    string invalid in new[]
    {
        "",
        "Sue 1: cats: 0",
        "Sue 1: unknown: 0",
        "Sue 1: cars: 2\nSue 2: cars: 2",
    }
)
{
    bool rejected = false;
    try
    {
        Solve(invalid);
    }
    catch (FormatException)
    {
        rejected = true;
    }
    Check(rejected);
}
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), true)}");
