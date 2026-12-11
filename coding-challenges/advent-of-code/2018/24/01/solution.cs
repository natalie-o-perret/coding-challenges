#:project ../Battle.csproj
using System;
using System.IO;
static long Solve(string source)
{
    var result = Battle.Fight(Battle.Parse(source));
    if (result.Winner < 0) throw new ArgumentException("Stalemate has no winning army");
    return result.Units;
}
Battle.Check();
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
