using System;
using System.IO;
using System.Linq;

int LiteralOverhead(string literal)
{
    if (literal.Length < 2 || literal[0] != '"' || literal[^1] != '"')
        throw new ArgumentException("Expected a quoted literal");
    int overhead = 2;
    for (int i = 1; i < literal.Length - 1; )
    {
        char c = literal[i];
        if (c == '"' || c < 32)
            throw new ArgumentException("Unescaped quote or control character");
        if (c != '\\')
            i++;
        else if (i + 1 < literal.Length - 1 && (literal[i + 1] == '\\' || literal[i + 1] == '"'))
        {
            overhead++;
            i += 2;
        }
        else if (
            i + 3 < literal.Length - 1
            && literal[i + 1] == 'x'
            && Uri.IsHexDigit(literal[i + 2])
            && Uri.IsHexDigit(literal[i + 3])
        )
        {
            overhead += 3;
            i += 4;
        }
        else
            throw new ArgumentException("Invalid escape");
    }
    return overhead;
}

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}

Check(new[] { "\"\"", "\"abc\"", "\"aaa\\\"aaa\"", "\"\\x27\"" }.Sum(LiteralOverhead) == 12);
Check(LiteralOverhead("\"\\\\\"") == 3);
Check(LiteralOverhead("\"e\u0301🙂\"") == 2);
foreach (
    string invalid in new[]
    {
        "",
        "\"",
        "abc",
        "\"\\q\"",
        "\"\\x0\"",
        "\"\\xgg\"",
        "\"a\"b\"",
        "\"\\\"",
        "\"\t\"",
    }
)
{
    bool rejected = false;
    try
    {
        LiteralOverhead(invalid);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}

Console.WriteLine($"C#: {File.ReadAllLines("../input.txt").Sum(LiteralOverhead)}");
