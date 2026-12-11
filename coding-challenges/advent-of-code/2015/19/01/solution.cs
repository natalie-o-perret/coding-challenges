using System;
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;

static ((string Left, string Right)[] Rules, string Target) Parse(string text)
{
    var sections = text.Trim().Replace("\r\n", "\n").Split("\n\n");
    if (sections.Length != 2 || !Regex.IsMatch(sections[1], @"\A[A-Za-z0-9]+\z"))
        throw new ArgumentException("Expected rules, a blank line, and one molecule");
    var rules = new List<(string, string)>();
    foreach (string line in sections[0].Split('\n'))
    {
        var m = Regex.Match(line, @"\A([A-Za-z0-9]+) => ([A-Za-z0-9]+)\z");
        if (!m.Success)
            throw new ArgumentException("Invalid replacement rule");
        rules.Add((m.Groups[1].Value, m.Groups[2].Value));
    }
    return (rules.ToArray(), sections[1]);
}

static int Solve(string text)
{
    var (rules, target) = Parse(text);
    var results = new HashSet<string>();
    foreach (var (left, right) in rules)
        for (int i = 0; i + left.Length <= target.Length; i++)
            if (target.AsSpan(i, left.Length).SequenceEqual(left))
                results.Add(target[..i] + right + target[(i + left.Length)..]);
    return results.Count;
}

static void Check(bool condition)
{
    if (!condition)
        throw new Exception("Self-check failed");
}
string sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n";
Check(Solve(sample + "HOH") == 4 && Solve(sample + "HOHOHO") == 7);
Check(Solve("H => OO\n\nH2O") == 1 && Solve("e => He\nH => HO\n\nHOe") == 2);
Check(Solve("H => O\n\nHeH") == 2 && Solve("AA => B\n\nAAA") == 2);
Check(Solve("H => H\nH => H\n\nHH") == 1);
foreach (string invalid in new[] { "H => HO\nHOH", "H => H!\n\nH", "H => O\n\nH\nO", " => O\n\nH" })
{
    bool rejected = false;
    try
    {
        Parse(invalid);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
