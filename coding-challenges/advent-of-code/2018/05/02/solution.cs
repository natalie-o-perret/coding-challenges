using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

static int Solve(string source)
{
    var polymer = source.Trim();
    if (!polymer.All(char.IsAsciiLetter))
        throw new FormatException("Expected ASCII letters");
    var best = polymer.Length;
    for (var skip = 'a'; skip <= 'z'; skip++)
    {
        var stack = new Stack<char>();
        foreach (var c in polymer)
        {
            if ((c | 32) == skip)
                continue;
            if (stack.Count > 0 && (stack.Peek() ^ c) == 32)
                stack.Pop();
            else
                stack.Push(c);
        }
        best = Math.Min(best, stack.Count);
    }
    return best;
}
if (Solve("dabAcCaCBAcCcaDA") != 4 || Solve("abBA") != 0 || Solve("aabAAB") != 0)
    throw new Exception("Assertion");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
