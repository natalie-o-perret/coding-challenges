#:project ../Solver.csproj
Day.Checks();
Console.WriteLine($"C#: {Day.Answer(File.ReadAllText("../input.txt"), false)}");
