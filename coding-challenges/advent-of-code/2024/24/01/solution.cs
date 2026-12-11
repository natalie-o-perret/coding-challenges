#:project ../CrossedWires.csproj
using System.IO;

static System.Numerics.BigInteger Solve(string source)
{
    var (values, gates) = CrossedWires.Parse(source);
    return CrossedWires.Evaluate(values, gates);
}

CrossedWires.SelfTest();
System.Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
