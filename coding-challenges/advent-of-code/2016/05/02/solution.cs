#:project ../../common/Aoc2016.csproj
using System.Text.RegularExpressions;
if (Password("abc", 1, 1, 2) != "89" || Password("abc", 2, 1, 2) != "30") throw new Exception("password sample");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
static string Solve(string s, int part)
{

    var door = s.Trim(); if (door.Length == 0 || door.Any(char.IsWhiteSpace)) throw new FormatException("invalid door id"); return Password(door, part, 5, 8);

}
static string Password(string door, int part, int zeros, int size) { var output = new char[size]; int filled = 0; for (long i = 0; filled < size; i++) { var h = Aoc2016.Hashing.Md5(door + i); if (!h.StartsWith(new string('0', zeros), StringComparison.Ordinal)) continue; if (part == 1) output[filled++] = h[zeros]; else { int p = h[zeros] - '0'; if (p >= 0 && p < size && output[p] == '\0') { output[p] = h[zeros + 1]; filled++; } } } return new string(output); }
