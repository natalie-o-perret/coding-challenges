#:project ../common.csproj
if (Day.Solve("shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag.", 2) != 8) throw new Exception("Nested bag count assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 2)}");
