#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string[] Words(string s) => s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
static string Solve(string source, int part)
{
    var banks = Words(source).Select(long.Parse).ToArray(); Require(banks.Length > 0 && banks.All(v => v >= 0)); var seen = new Dictionary<string, long>(); long steps = 0; while (true) { var key = string.Join(",", banks); if (seen.TryGetValue(key, out long first)) return (part == 1 ? steps : steps - first).ToString(); seen.Add(key, steps); int index = Array.IndexOf(banks, banks.Max()); long blocks = banks[index]; banks[index] = 0; for (int i = 0; i < banks.Length; i++) banks[i] = checked(banks[i] + blocks / banks.Length); for (int k = 1; k <= blocks % banks.Length; k++) banks[(index + k) % banks.Length]++; steps++; }
}
Require(Solve("0", 2) == "1");
Require(Solve("1 1", 2) == "2");
Require(Solve("0 2 7 0", 2) == "4");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
