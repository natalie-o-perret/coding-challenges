#:project ../../device/Device.csproj
static long Solve(string source) => Device.Solve(source, 21, 2);
Device.SelfTest();
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
