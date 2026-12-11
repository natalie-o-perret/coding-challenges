#:project ../Jigsaw.csproj

string WaterRoughness(string source) => Jigsaw.Solve(source, 2);

Jigsaw.Check();
Console.WriteLine($"C#: {WaterRoughness(File.ReadAllText("../input.txt"))}");
