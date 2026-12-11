static int Solve(string source)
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
    var beams = new HashSet<int> { starts[0].x };
    var total = 0;
    foreach (var row in rows[(starts[0].y + 1)..])
    {
        var following = new HashSet<int>();
        foreach (var col in beams)
        {
            if (row[col] == '^')
            {
                total = checked(total + 1);
                if (col > 0)
                    following.Add(col - 1);
                if (col + 1 < width)
                    following.Add(col + 1);
            }
            else
                following.Add(col);
        }
        beams = following;
    }
    return total;
}

if (Solve("..S..\n.....\n..^..\n.^.^.\n..^..\n.....\n") != 4 || Solve("S\n^\n^\n") != 1)
    throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
