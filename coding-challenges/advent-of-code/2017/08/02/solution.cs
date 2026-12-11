#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string[] Words(string s) => s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
static string Solve(string source, int part)
{
    var registers = new Dictionary<string, long>(); long highest = 0; foreach (var line in source.Trim().Split('\n')) { var f = Words(line); Require(f.Length == 7 && f[3] == "if" && (f[1] == "inc" || f[1] == "dec")); registers.TryAdd(f[0], 0); registers.TryAdd(f[4], 0); long a = registers[f[4]], b = long.Parse(f[6]), amount = long.Parse(f[2]); bool yes = f[5] switch { ">" => a > b, "<" => a < b, ">=" => a >= b, "<=" => a <= b, "==" => a == b, "!=" => a != b, _ => throw new Exception("invalid comparison") }; if (yes) { registers[f[0]] = checked(registers[f[0]] + (f[1] == "inc" ? amount : -amount)); highest = Math.Max(highest, registers[f[0]]); } }
    return (part == 1 ? (registers.Count == 0 ? 0 : registers.Values.Max()) : highest).ToString();
}
Require(Solve("a dec 1 if b == 0", 2) == "0");
Require(Solve("a inc 5 if a == 0\na dec 10 if a == 5", 2) == "5");
Require(Solve("b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10", 2) == "10");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
