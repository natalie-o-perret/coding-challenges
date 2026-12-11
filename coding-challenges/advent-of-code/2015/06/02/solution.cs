using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

long Solve(string source)
{
    var lights = new int[1000000];
    foreach (string line in source.Split('\n').Select(line => line.Trim()).Where(line => line.Length > 0))
    {
        var match = Regex.Match(line, @"^(turn on|turn off|toggle) ([0-9]+),([0-9]+) through ([0-9]+),([0-9]+)$");
        if (!match.Success) throw new FormatException($"Invalid instruction: {line}");
        string operation = match.Groups[1].Value;
        int x1 = int.Parse(match.Groups[2].Value), y1 = int.Parse(match.Groups[3].Value);
        int x2 = int.Parse(match.Groups[4].Value), y2 = int.Parse(match.Groups[5].Value);
        if (!(0 <= x1 && x1 <= x2 && x2 < 1000 && 0 <= y1 && y1 <= y2 && y2 < 1000))
            throw new FormatException($"Invalid rectangle: {line}");
        for (int y = y1; y <= y2; y++)
            for (int x = x1; x <= x2; x++)
            {
                int i = y * 1000 + x;
                lights[i] = operation == "turn off" ? Math.Max(0, lights[i] - 1) : lights[i] + (operation == "toggle" ? 2 : 1);
            }
    }
    return lights.Sum(value => (long)value);
}

void Check(bool condition)
{
    if (!condition) throw new Exception("Self-check failed");
}

Check(Solve("turn on 0,0 through 0,0") == 1);
Check(Solve("toggle 0,0 through 999,999") == 2000000);
Check(Solve("turn off 0,0 through 999,999") == 0);
Check(Solve("turn on 999,999 through 999,999\nturn off 999,999 through 999,999\nturn off 999,999 through 999,999") == 0);
Check(Solve("") == 0);

Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
