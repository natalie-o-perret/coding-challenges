#:project ../common.csproj
if (Day.Solve("byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678", 2) != 0) throw new Exception("Invalid passport assertion");
if (Day.Solve("byr:2000 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678", 2) != 1) throw new Exception("Valid passport assertion");
Console.WriteLine($"C#: {Day.Solve(File.ReadAllText("../input.txt"), 2)}");
