#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string[] Words(string s) => s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
static string Solve(string source, int part)
{
    var jumps = Words(source).Select(long.Parse).ToArray(); long position = 0, steps = 0; while (position >= 0 && position < jumps.Length) { long offset = jumps[position]; jumps[position] = checked(offset + (part == 2 && offset >= 3 ? -1 : 1)); position = checked(position + offset); steps++; }
    return steps.ToString();
}
Require(Solve("-1", 2) == "1");
Require(Solve("0\n3\n0\n1\n-3", 2) == "10");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
