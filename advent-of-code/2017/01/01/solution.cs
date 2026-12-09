#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string Solve(string source, int part)
{
    var s = source.Trim(); Require(s.Length > 0 && s.All(c => c >= '0' && c <= '9')); Require(part == 1 || s.Length % 2 == 0); int step = part == 1 ? 1 : s.Length / 2; long sum = 0; for (int i = 0; i < s.Length; i++) if (s[i] == s[(i + step) % s.Length]) sum += s[i] - '0'; return sum.ToString();
}
Require(Solve("1212", 1) == "0");
Require(Solve("1111", 1) == "4");
Require(Solve("1122", 1) == "3");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 1));
