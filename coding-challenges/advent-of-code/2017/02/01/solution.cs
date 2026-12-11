#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string[] Words(string s) => s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
static string Solve(string source, int part)
{
    long answer = 0; foreach (var line in source.Trim().Split('\n')) { var row = Words(line).Select(long.Parse).ToArray(); Require(row.Length > 0 && row.All(v => v > 0)); if (part == 1) answer += row.Max() - row.Min(); else { var pairs = new List<long>(); for (int i = 0; i < row.Length; i++) for (int j = i + 1; j < row.Length; j++) { long a = Math.Max(row[i], row[j]), b = Math.Min(row[i], row[j]); if (a % b == 0) pairs.Add(a / b); } Require(pairs.Count == 1); answer += pairs[0]; } }
    return answer.ToString();
}
Require(Solve("2 4\n3 9", 1) == "8");
Require(Solve("5 9 2 8\n9 4 7 3\n3 8 6 5", 1) == "18");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 1));
