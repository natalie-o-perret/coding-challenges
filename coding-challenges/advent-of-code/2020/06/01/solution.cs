#:project ../common.csproj
if (Day.Solve("ab\nac\n\nb", 1) != 4) throw new Exception("Answer union assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 1)}");
