#:project ../Solver.csproj
Day.Checks();
System.Console.WriteLine($"C#: {Day.Answer(System.IO.File.ReadAllText("../input.txt"), false)}");
