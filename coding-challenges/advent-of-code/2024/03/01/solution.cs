using System.Diagnostics;
using System.Text.RegularExpressions;

static long Solve(string source, bool part2)
{
    long total = 0;
    var enabled = true;
    foreach (Match m in Regex.Matches(source, @"mul\(([0-9]{1,3}),([0-9]{1,3})\)|do\(\)|don't\(\)"))
        if (m.Value == "do()") enabled = true;
        else if (m.Value == "don't()") enabled = false;
        else if (!part2 || enabled) total = checked(total + long.Parse(m.Groups[1].Value) * long.Parse(m.Groups[2].Value));
    return total;
}

Debug.Assert(Solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", false) == 47);
Debug.Assert(Solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", true) == 27);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
