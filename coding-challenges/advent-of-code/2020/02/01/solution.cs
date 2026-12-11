#:project ../common.csproj
if (Day.Solve("1-3 a: abcde\n1-3 b: cdefg\n2-9 c: ccccccccc", 1) != 2) throw new Exception("Password count assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 1)}");
