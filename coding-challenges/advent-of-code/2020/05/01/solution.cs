#:project ../common.csproj
if (Day.Solve("BFFFBBFRRR\nFFFBBBFRRR\nBBFFBBFRLL", 1) != 820) throw new Exception("Seat decoding assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 1)}");
