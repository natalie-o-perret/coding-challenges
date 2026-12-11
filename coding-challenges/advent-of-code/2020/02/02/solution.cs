#:project ../common.csproj
if (Day.Solve("1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc", 2) != 1) throw new Exception("Password position assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 2)}");
