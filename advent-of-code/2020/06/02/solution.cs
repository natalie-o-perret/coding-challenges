#:project ../common.csproj
if (Day.Solve("ab\nac\n\nb", 2) != 2) throw new Exception("Answer intersection assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 2)}");
