#:project ../CrossedWires.csproj
using System.IO;

static string Solve(string source)
{
    var (values, gates) = CrossedWires.Parse(source);
    return CrossedWires.Repair(values, gates);
}

CrossedWires.SelfTest();
System.Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
