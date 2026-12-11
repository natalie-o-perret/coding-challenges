using System.Diagnostics;

static long MaxJoltage(string bank, int width)
{
    if (width < 1 || width > 12 || bank.Length < width || bank.Any(c => c < '1' || c > '9'))
        throw new FormatException("Expected enough batteries, each rated 1 through 9");
    var start = 0;
    long value = 0;
    for (var remaining = width; remaining > 0; remaining--)
    {
        var best = start;
        for (var index = start + 1; index <= bank.Length - remaining; index++)
            if (bank[index] > bank[best]) best = index;
        value = value * 10 + bank[best] - '0';
        start = best + 1;
    }
    return value;
}

static long TotalJoltage(string source, int width)
{
    long total = 0;
    foreach (var bank in source.TrimEnd('\r', '\n').Split('\n'))
        total = checked(total + MaxJoltage(bank.TrimEnd('\r'), width));
    return total;
}

Debug.Assert(MaxJoltage("123456789123", 2) == 93);
Debug.Assert(MaxJoltage("9123456789123", 12) == 923456789123);
Debug.Assert(MaxJoltage("111111111119", 12) == 111111111119);
Debug.Assert(MaxJoltage("999999999999", 12) == 999999999999);
const string example = "123456789123\n9123456789123\n111111111119";
Debug.Assert(TotalJoltage(example, 2) == 211);
Debug.Assert(TotalJoltage(example, 12) == 1158024689365);
Console.WriteLine($"C#: {TotalJoltage(File.ReadAllText("../input.txt"), 12)}");
