#:project ../common.csproj
if (Day.Solve("1010\n1010\n1000\n500\n520", 1) != 1020100) throw new Exception("Expense pair assertion");
if (Day.Solve("1010\n1010\n1000\n500\n520", 2) != 260000000) throw new Exception("Expense triple assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 1)}");
