using System;
using System.IO;
using System.Linq;
using System.Numerics;
using System.Text.RegularExpressions;

(BigInteger Row, BigInteger Column) Parse(string text)
{
    var pair = Regex.Match(text, @"\A\s*([0-9]+)\s+([0-9]+)\s*\z");
    BigInteger row,
        column;
    if (pair.Success)
    {
        row = BigInteger.Parse(pair.Groups[1].Value);
        column = BigInteger.Parse(pair.Groups[2].Value);
    }
    else
    {
        text = text.ToLowerInvariant();
        var labels = Regex
            .Matches(text, @"\b(?:row|column)\b")
            .Select(m => m.Value)
            .Order()
            .ToArray();
        var matches = Regex.Matches(text, @"\b(row|column)\s+([0-9]+)\b");
        if (!labels.SequenceEqual(new[] { "column", "row" }) || matches.Count != 2)
            throw new ArgumentException("Expected one row and one column, or two integers");
        var values = matches.ToDictionary(
            m => m.Groups[1].Value,
            m => BigInteger.Parse(m.Groups[2].Value)
        );
        row = values["row"];
        column = values["column"];
    }
    if (row <= 0 || column <= 0)
        throw new ArgumentException("Row and column must be positive");
    return (row, column);
}

BigInteger Code(BigInteger row, BigInteger column)
{
    if (row <= 0 || column <= 0)
        throw new ArgumentException("Row and column must be positive");
    var diagonal = row + column - 2;
    var index = diagonal * (diagonal + 1) / 2 + column - 1;
    return 20151125 * BigInteger.ModPow(252533, index, 33554393) % 33554393;
}

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}
Check(Code(1, 1) == 20151125);
Check(Code(2, 1) == 31916031);
Check(Code(1, 2) == 18749137);
Check(Code(6, 6) == 27995004);
Check(Parse("row 6, column 6") == (6, 6));
Check(Parse(" 2\n1 ") == (2, 1));
Check(Parse("Ignore 17: column 2, row 1.") == (1, 2));
foreach (
    string invalid in new[]
    {
        "",
        "0 1",
        "-1 2",
        "1 2 3",
        "row 1",
        "row -1, column 2",
        "row 1, column 0",
        "row 1, row 2, column 3",
        "row 1x, column 2",
    }
)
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
foreach (var (r, c) in new[] { (0, 1), (1, 0), (-1, 2) })
{
    bool rejected = false;
    try
    {
        Code(r, c);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}
var (row, column) = Parse(File.ReadAllText("../input.txt"));
Console.WriteLine($"C#: {Code(row, column)}");
