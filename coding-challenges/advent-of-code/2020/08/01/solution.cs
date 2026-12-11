#:project ../common.csproj
if (Day.Solve("jmp +0\nacc +4", 1) != 0) throw new Exception("Loop detection assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 1)}");
