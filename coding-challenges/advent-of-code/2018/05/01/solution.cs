using System;
using System.Collections.Generic;
using System.IO;

static int Solve(string source)
{
    var stack = new Stack<char>();
    foreach (var c in source.Trim())
    {
        if (!char.IsAsciiLetter(c))
            throw new FormatException("Expected ASCII letters");
        if (stack.Count > 0 && (stack.Peek() ^ c) == 32)
            stack.Pop();
        else
            stack.Push(c);
    }
    return stack.Count;
}
if (Solve("dabAcCaCBAcCcaDA") != 10 || Solve("abBA") != 0 || Solve("aabAAB") != 6)
    throw new Exception("Assertion");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
