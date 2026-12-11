using System.Numerics;

static BigInteger Solve(string source)
{
    var rows = source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n');
    var width = rows[0].Length;
    if (width == 0 || rows.Any(r => r.Length != width || r.Any(c => !".^S".Contains(c))))
        throw new FormatException("Invalid manifold");
    var starts = (
        from y in Enumerable.Range(0, rows.Length)
        from x in Enumerable.Range(0, width)
        where rows[y][x] == 'S'
        select (y, x)
    ).ToArray();
    if (starts.Length != 1)
        throw new FormatException("Expected one start");
    var beams = new BigInteger[width];
    beams[starts[0].x] = 1;
    BigInteger escaped = 0;
    foreach (var row in rows[(starts[0].y + 1)..])
    {
        var following = new BigInteger[width];
        for (var col = 0; col < width; col++)
        {
            var destinations = row[col] == '^' ? new[] { col - 1, col + 1 } : new[] { col };
            foreach (var dest in destinations)
            {
                if (dest >= 0 && dest < width)
                    following[dest] += beams[col];
                else
                    escaped += beams[col];
            }
        }
        beams = following;
    }
    return escaped + beams.Aggregate(BigInteger.Zero, (a, b) => a + b);
}

if (
    Solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n") != 6
    || Solve("S\n^\n^\n") != 2
    || Solve("S.\n^.\n") != 2
)
    throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
