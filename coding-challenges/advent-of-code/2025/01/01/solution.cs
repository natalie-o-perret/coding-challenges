using System.Diagnostics;
using System.Text.RegularExpressions;

static long Password(string source, bool clicks)
{
    long position = 50, total = 0;
    var text = source.TrimEnd('\r', '\n');
    foreach (var raw in text.Length == 0 ? Array.Empty<string>() : text.Split('\n'))
    {
        var line = raw.TrimEnd('\r');
        if (!Regex.IsMatch(line, "^[LR][0-9]+$"))
            throw new FormatException("Expected L/R and a nonnegative distance");
        long distance = long.Parse(line[1..]), remainder = distance % 100;
        var extra = line[0] == 'R' ? position + remainder >= 100 : position > 0 && remainder >= position;
        var crossings = distance / 100 + (extra ? 1 : 0);
        position = (position + (line[0] == 'R' ? remainder : -remainder) + 100) % 100;
        total = checked(total + (clicks ? crossings : position == 0 ? 1 : 0));
    }
    return total;
}

const string example = "L50\nL100\nR200\nL0\nR1\nL101\nR1000";
Debug.Assert(Password(example, false) == 6);
Debug.Assert(Password(example, true) == 16);
Debug.Assert(Password("L50\nL0\nR0\nL1\nR1", true) == 2);
Debug.Assert(Password("R1050", true) == 11);
Debug.Assert(Password("L1050", true) == 11);
Debug.Assert(Password("", true) == 0);
Console.WriteLine($"C#: {Password(File.ReadAllText("../input.txt"), false)}");
