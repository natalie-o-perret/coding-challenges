using System.Numerics;

static BigInteger Number(string s)
{
    if (s.Length == 0 || s.Any(c => c < '0' || c > '9'))
        throw new FormatException("Invalid ID");
    return BigInteger.Parse(s);
}

static int Solve(string source)
{
    var sections = source.Replace("\r\n", "\n").Trim().Split("\n\n");
    if (sections.Length != 2)
        throw new FormatException("Expected ranges and IDs");
    var ranges = sections[0]
        .Split('\n')
        .Select(line =>
        {
            var fields = line.Split('-');
            if (fields.Length != 2)
                throw new FormatException("Invalid range");
            var (low, high) = (Number(fields[0]), Number(fields[1]));
            if (low > high)
                throw new FormatException("Reversed range");
            return (low, high);
        })
        .ToArray();
    return sections[1]
        .Split('\n')
        .Select(Number)
        .Count(id => ranges.Any(r => r.low <= id && id <= r.high));
}

if (Solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n") != 3 || Solve("0-0\n\n0\n0\n1\n") != 2)
    throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
