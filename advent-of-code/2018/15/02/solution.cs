#:project ../combat.csproj
Combat.Check();
System.Console.WriteLine($"C#: {Combat.Solve(System.IO.File.ReadAllText("../input.txt"), true)}");
