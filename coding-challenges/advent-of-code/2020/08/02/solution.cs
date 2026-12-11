#:project ../common.csproj
if (Day.Solve("jmp +0\nacc +4", 2) != 4) throw new Exception("Self-loop repair assertion");
if (Day.Solve("nop +0\nacc +3\njmp -1\nacc +7", 2) != 10) throw new Exception("Backward-jump repair assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 2)}");
