#:project ../../NetSolvers/NetSolvers.csproj
using AoC2022;
System.Diagnostics.Debug.Assert(Day16.Solve("Valve AA has flow rate=0; tunnel leads to valve BB\nValve BB has flow rate=3; tunnel leads to valve AA", 2) == 72);
var disconnected = "Valve AA has flow rate=0; tunnel leads to valve ZZ\nValve ZZ has flow rate=3; tunnel leads to valve AA\n" + string.Join('\n', Enumerable.Range(0, 70).Select(i => { string name = $"B{(char)('A' + i / 26)}{(char)('A' + i % 26)}"; return $"Valve {name} has flow rate=1; tunnel leads to valve {name}"; }));
System.Diagnostics.Debug.Assert(Day16.Solve(disconnected, 2) == 72);
Console.WriteLine($"C#: {Day16.Solve(File.ReadAllText("../input.txt"), 2)}");
