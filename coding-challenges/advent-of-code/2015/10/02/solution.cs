using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;

bool ValidInput(string text) => text.Length > 0 && text.All(digit => digit >= '0' && digit <= '9');

string LookAndSay(string text)
{
    var output = new StringBuilder();
    int start = 0;
    while (start < text.Length)
    {
        int end = start + 1;
        while (end < text.Length && text[end] == text[start])
        {
            end++;
        }
        output.Append(end - start).Append(text[start]);
        start = end;
    }
    return output.ToString();
}

foreach (
    var (source, expected) in new[]
    {
        ("1", "11"),
        ("11", "21"),
        ("21", "1211"),
        ("1211", "111221"),
        ("111221", "312211"),
        ("", ""),
        ("111111111111", "121"),
    }
)
{
    Debug.Assert(LookAndSay(source) == expected);
}
Debug.Assert(ValidInput("0123456789"));
Debug.Assert(!ValidInput(""));
Debug.Assert(!ValidInput("12x"));
Debug.Assert(!ValidInput("\u0661"));

string sequence = File.ReadAllText("../input.txt").Trim();
if (!ValidInput(sequence))
{
    throw new FormatException("Input must be non-empty ASCII decimal digits");
}
for (int iteration = 0; iteration < 50; iteration++)
{
    sequence = LookAndSay(sequence);
}
Console.WriteLine($"C#: {sequence.Length}");
