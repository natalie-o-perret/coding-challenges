using System.Diagnostics;
using System.Numerics;
using System.Text.RegularExpressions;

static List<(int X, int Y)[]> Orientations((int X, int Y)[] cells)
{
    var variants = new Dictionary<string, (int X, int Y)[]>();
    foreach (var flip in new[] { 1, -1 })
    {
        var shape = cells.Select(p => (X: p.X, Y: p.Y * flip)).ToArray();
        for (var turn = 0; turn < 4; turn++)
        {
            var left = shape.Min(p => p.X);
            var top = shape.Min(p => p.Y);
            var normal = shape.Select(p => (X: p.X - left, Y: p.Y - top))
                .OrderBy(p => p.Y).ThenBy(p => p.X).ToArray();
            variants.TryAdd(string.Join("|", normal.Select(p => $"{p.X},{p.Y}")), normal);
            shape = shape.Select(p => (X: -p.Y, Y: p.X)).ToArray();
        }
    }
    return variants.Values.ToList();
}

static bool Fits(List<(int X, int Y)[]> shapes, int width, int height, int[] counts)
{
    if (width <= 0 || height <= 0 || counts.Length != shapes.Count || counts.Any(n => n < 0))
        throw new FormatException("invalid region");
    // Keep the search frontier on the shorter side.
    (width, height) = (Math.Min(width, height), Math.Max(width, height));
    var size = checked(width * height);
    var area = shapes.Select((shape, i) => checked((long)shape.Length * counts[i])).Sum();
    if (area > size) return false;
    var side = shapes.Max(shape => shape.Max(p => Math.Max(p.X, p.Y) + 1));
    var pieces = counts.Sum();
    // Disjoint bounding squares are a constructive fit, not just an area test.
    if (pieces <= checked((width / side) * (height / side))) return true;
    var byCell = Enumerable.Range(0, size).Select(_ => new List<(int Shape, BigInteger Mask)>()).ToArray();
    for (var i = 0; i < shapes.Count; i++)
    {
        if (counts[i] == 0) continue;
        var placements = new HashSet<BigInteger>();
        foreach (var variant in Orientations(shapes[i]))
        {
            var w = variant.Max(p => p.X) + 1;
            var h = variant.Max(p => p.Y) + 1;
            for (var y = 0; y + h <= height; y++)
                for (var x = 0; x + w <= width; x++)
                {
                    BigInteger mask = 0;
                    foreach (var p in variant) mask |= BigInteger.One << ((y + p.Y) * width + x + p.X);
                    placements.Add(mask);
                }
        }
        if (placements.Count == 0) return false;
        foreach (var mask in placements.Order())
            for (var cell = 0; cell < size; cell++)
                if ((mask & (BigInteger.One << cell)) != 0) byCell[cell].Add((i, mask));
    }
    counts = (int[])counts.Clone();
    var failed = new HashSet<(BigInteger, string)>();
    bool Pack(BigInteger blocked, int slack, int remaining)
    {
        if (remaining == 0) return true;
        var key = (blocked, string.Join(",", counts));
        if (failed.Contains(key)) return false;
        var cell = 0;
        while (cell < size && (blocked & (BigInteger.One << cell)) != 0) cell++;
        if (cell == size) return false;
        foreach (var (index, mask) in byCell[cell])
        {
            if (counts[index] == 0 || (blocked & mask) != 0) continue;
            counts[index]--;
            var answer = Pack(blocked | mask, slack, remaining - 1);
            counts[index]++;
            if (answer) return true;
        }
        if (slack > 0 && Pack(blocked | (BigInteger.One << cell), slack - 1, remaining)) return true;
        failed.Add(key);
        return false;
    }
    return Pack(BigInteger.Zero, size - (int)area, pieces);
}

static int Solve(string source)
{
    var shapes = new List<(int X, int Y)[]>();
    var regions = new List<string>();
    foreach (var block in Regex.Split(source.Replace("\r", "").Trim(), @"\n\s*\n"))
    {
        var lines = block.Split('\n');
        if (Regex.IsMatch(lines[0], @"^\d+:$"))
        {
            if (int.Parse(lines[0][..^1]) != shapes.Count || lines.Length < 2)
                throw new FormatException("invalid shape index");
            var rows = lines.Skip(1).ToArray();
            if (rows.Any(row => row.Length != rows[0].Length || row.Any(c => c != '#' && c != '.')))
                throw new FormatException("invalid shape");
            var cells = rows.SelectMany((row, y) => row.Select((c, x) => (c, x, y)))
                .Where(p => p.c == '#').Select(p => (X: p.x, Y: p.y)).ToArray();
            if (cells.Length == 0) throw new FormatException("empty shape");
            var left = cells.Min(p => p.X);
            var top = cells.Min(p => p.Y);
            shapes.Add(cells.Select(p => (p.X - left, p.Y - top)).ToArray());
        }
        else regions.AddRange(lines);
    }
    if (shapes.Count == 0) throw new FormatException("missing shapes");
    return regions.Count(line =>
    {
        var match = Regex.Match(line.Trim(), @"^(\d+)x(\d+):\s*(\d+(?:\s+\d+)*)$");
        if (!match.Success) throw new FormatException("invalid region");
        var counts = Regex.Split(match.Groups[3].Value, @"\s+").Select(int.Parse).ToArray();
        return Fits(shapes, int.Parse(match.Groups[1].Value), int.Parse(match.Groups[2].Value), counts);
    });
}

var cup = new[] { (0, 0), (1, 0), (2, 0), (0, 1), (0, 2), (1, 2), (2, 2) };
Debug.Assert(Fits([cup], 4, 4, [2]));
Debug.Assert(!Fits([cup], 3, 5, [2]));
Debug.Assert(Fits([[(0, 0), (1, 0), (2, 0)]], 1, 3, [1]));
Debug.Assert(Orientations([(0, 0), (0, 1), (0, 2), (1, 2)]).Count == 8);
Debug.Assert(Solve("0:\n##\n\n2x2: 2\n1x3: 2\n") == 1);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
