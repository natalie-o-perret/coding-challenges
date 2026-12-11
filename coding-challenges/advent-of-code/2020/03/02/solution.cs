#:project ../common.csproj
if (Day.Solve("#..\n###\n###\n###\n###", 2) != 512) throw new Exception("Tree product assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 2)}");
