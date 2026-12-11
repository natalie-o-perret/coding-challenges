#:project ../../device/Device.csproj
static long Solve(string source) => Device.Solve(source, 16, 1);
Device.SelfTest();
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
