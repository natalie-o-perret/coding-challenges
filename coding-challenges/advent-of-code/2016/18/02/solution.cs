using System;
using System.IO;
using System.Numerics;

static long Solve(string source, int rows)
{
    string text = source.Trim();
    if (text.Length == 0 || rows < 0) throw new ArgumentException("Invalid row");
    BigInteger row = 0;
    foreach (char c in text)
    {
        if (c != '.' && c != '^') throw new ArgumentException("Invalid tile");
        row = (row << 1) + (c == '^' ? 1 : 0);
    }
    BigInteger mask = (BigInteger.One << text.Length) - 1;
    long safe = 0;
    for (int i = 0; i < rows; i++)
    {
        safe += text.Length - (long)BigInteger.PopCount(row);
        row = ((row << 1) ^ (row >> 1)) & mask;
    }
    return safe;
}
if (Solve(".^^.^.^^^^", 10) != 38 || Solve("^", 2) != 1) throw new Exception("Assertion failed");
if (Solve("^" + new string('.', 63) + "^", 2) != 126) throw new Exception("Word boundary assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), 400000)}");
