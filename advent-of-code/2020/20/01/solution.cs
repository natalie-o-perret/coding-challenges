#:project ../Jigsaw.csproj

string CornerProduct(string source) => Jigsaw.Solve(source, 1);

Jigsaw.Check();
Console.WriteLine($"C#: {CornerProduct(File.ReadAllText("../input.txt"))}");
