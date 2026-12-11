using System.Numerics;

static BigInteger Solve(string source)
{
    var rows = source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n');
    if (
        rows.Length < 2
        || rows[..^1].Any(r => r.Any(c => c != ' ' && (c < '0' || c > '9')))
        || rows[^1].Any(c => c != ' ' && c != '+' && c != '*')
    )
        throw new FormatException("Invalid worksheet");
    var ops = rows[^1].Split(' ', StringSplitOptions.RemoveEmptyEntries);
    var data = rows[..^1]
        .Select(r =>
            r.Split(' ', StringSplitOptions.RemoveEmptyEntries).Select(BigInteger.Parse).ToArray()
        )
        .ToArray();
    if (
        ops.Length == 0
        || ops.Any(op => op != "+" && op != "*")
        || data.Any(r => r.Length != ops.Length)
    )
        throw new FormatException("Ragged worksheet");
    BigInteger total = 0;
    for (var col = 0; col < ops.Length; col++)
    {
        var value = ops[col] == "+" ? BigInteger.Zero : BigInteger.One;
        foreach (var row in data)
            value = ops[col] == "+" ? value + row[col] : value * row[col];
        total += value;
    }
    return total;
}

if (Solve(" 12   3\n  4  25\n +   * \n") != 91 || Solve("1 0\n2 3\n+ *\n") != 3)
    throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
