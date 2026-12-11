#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string[] Words(string s) => s.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
static string Solve(string source, int part)
{
    int answer = 0; foreach (var line in source.Trim().Split('\n')) { var words = Words(line).Select(w => part == 1 ? w : string.Concat(w.Order())).ToArray(); if (words.Distinct().Count() == words.Length) answer++; }
    return answer.ToString();
}
Require(Solve("abc bca\nfoo bar\nx x\nabc cab bca", 1) == "3");
Require(Solve("aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca", 1) == "3");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 1));
