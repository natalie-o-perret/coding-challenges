#:project ../Battle.csproj
using System;
using System.IO;
static long Solve(string source) => Battle.MinimumWinningBoost(Battle.Parse(source));
Battle.Check();
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
