#:project ../common.csproj
if (Day.Solve("FFFFFFBLRL\nFFFFFFBLRR\nFFFFFFBRLR", 2) != 12) throw new Exception("Missing seat assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 2)}");
