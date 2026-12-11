#:project ../common.csproj
if (Day.Solve("#..\n###\n###\n###\n###", 1) != 4) throw new Exception("Tree count assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 1)}");
