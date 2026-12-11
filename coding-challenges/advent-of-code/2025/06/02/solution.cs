using System.Numerics;

static BigInteger Solve(string source)
{
    var raw = source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n');
    if (
        raw.Length < 2
        || raw[..^1].Any(r => r.Any(c => c != ' ' && (c < '0' || c > '9')))
        || raw[^1].Any(c => c != ' ' && c != '+' && c != '*')
    )
        throw new FormatException("Invalid worksheet");
    var width = raw.Max(r => r.Length);
    var rows = raw.Select(r => r.PadRight(width)).ToArray();
    BigInteger total = 0;
    var values = new List<BigInteger>();
    var ops = "";
    var problems = 0;
    for (var col = 0; col <= width; col++)
    {
        if (col == width || rows.All(r => r[col] == ' '))
        {
            if (values.Count != 0 || ops.Length != 0)
            {
                if (values.Count == 0 || ops.Length != 1)
                    throw new FormatException("Expected one operator per problem");
                total +=
                    ops == "+"
                        ? values.Aggregate(BigInteger.Zero, (a, b) => a + b)
                        : values.Aggregate(BigInteger.One, (a, b) => a * b);
                values.Clear();
                ops = "";
                problems++;
            }
        }
        else
        {
            var digits = new string(rows[..^1].Select(r => r[col]).Where(c => c != ' ').ToArray());
            if (digits.Length != 0)
                values.Add(BigInteger.Parse(digits));
            if (rows[^1][col] != ' ')
                ops += rows[^1][col];
        }
    }
    if (problems == 0)
        throw new FormatException("Empty worksheet");
    return total;
}

if (Solve(" 12   3\n  4  25\n +   * \n") != 95 || Solve("1 0\n2 3\n+ *\n") != 15)
    throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
