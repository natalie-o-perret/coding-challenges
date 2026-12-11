static long Solve(string source, int count = 1000)
{
    var points = source
        .Replace("\r\n", "\n")
        .TrimEnd('\n')
        .Split('\n')
        .Select(line =>
        {
            var fields = line.Split(',');
            if (fields.Length != 3)
                throw new FormatException("Expected three coordinates");
            return fields
                .Select(s =>
                {
                    var digits = s.StartsWith('-') ? s[1..] : s;
                    if (digits.Length == 0 || digits.Any(c => c < '0' || c > '9'))
                        throw new FormatException("Invalid coordinate");
                    var x = long.Parse(s);
                    if (x < -1000000000 || x > 1000000000)
                        throw new FormatException("Coordinate exceeds 10^9");
                    return x;
                })
                .ToArray();
        })
        .ToArray();
    var n = points.Length;
    // shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
    if (n < 2 || n > 3000)
        throw new FormatException("Expected 2..3000 boxes");
    var edges = new List<(UInt128 distance, int i, int j)>();
    for (var i = 0; i < n; i++)
    for (var j = i + 1; j < n; j++)
    {
        UInt128 distance = 0;
        for (var axis = 0; axis < 3; axis++)
        {
            var d = (Int128)points[i][axis] - points[j][axis];
            distance += (UInt128)(d * d);
        }
        edges.Add((distance, i, j));
    }
    edges.Sort();
    if (count < 0 || count > edges.Count)
        throw new FormatException("Not enough pairs");
    var parent = Enumerable.Range(0, n).ToArray();
    var sizes = Enumerable.Repeat(1, n).ToArray();
    int Root(int i)
    {
        while (parent[i] != i)
        {
            parent[i] = parent[parent[i]];
            i = parent[i];
        }
        return i;
    }
    foreach (var (_, i, j) in edges.Take(count))
    {
        var (a, b) = (Root(i), Root(j));
        if (a == b)
            continue;
        if (sizes[a] < sizes[b])
            (a, b) = (b, a);
        parent[b] = a;
        sizes[a] += sizes[b];
    }
    return Enumerable
        .Range(0, n)
        .Where(i => parent[i] == i)
        .Select(i => sizes[i])
        .OrderDescending()
        .Take(3)
        .Aggregate(1L, (a, b) => checked(a * b));
}

if (Solve("1,0,0\n2,0,0\n4,0,0\n8,0,0\n", 3) != 3 || Solve("1,0,0\n3,0,0\n5,0,0\n7,0,0\n", 2) != 3)
    throw new Exception("Assertion failed");
if (
    Solve("1,0,0\n4,100,100\n8,0,0\n12,100,100\n", 2) != 4
    || Solve("-999999998,0,0\n1,0,0\n1000000000,0,0\n1,1,0\n", 3) != 4
)
    throw new Exception("Assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
