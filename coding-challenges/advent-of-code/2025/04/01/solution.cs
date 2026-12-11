using System.Diagnostics;

static IEnumerable<(int X, int Y)> Neighbours((int X, int Y) point)
{
    for (var dy = -1; dy <= 1; dy++)
        for (var dx = -1; dx <= 1; dx++)
            if (dx != 0 || dy != 0) yield return (point.X + dx, point.Y + dy);
}

static int AccessibleRolls(string source, bool repeat)
{
    var rows = source.TrimEnd('\r', '\n').Split('\n').Select(row => row.TrimEnd('\r')).ToArray();
    if (rows[0].Length == 0 || rows.Any(row => row.Length != rows[0].Length || row.Any(c => c != '.' && c != '@')))
        throw new FormatException("Expected a nonempty rectangular grid of . and @");
    var rolls = new HashSet<(int X, int Y)>();
    for (var y = 0; y < rows.Length; y++)
        for (var x = 0; x < rows[y].Length; x++)
            if (rows[y][x] == '@') rolls.Add((x, y));
    bool Accessible((int X, int Y) point) => Neighbours(point).Count(rolls.Contains) < 4;
    var initial = rolls.Where(Accessible).ToArray();
    if (!repeat) return initial.Length;
    var pending = new Stack<(int X, int Y)>(initial);
    var removed = 0;
    while (pending.TryPop(out var point))
    {
        if (!rolls.Remove(point)) continue;
        removed++;
        foreach (var near in Neighbours(point))
            if (rolls.Contains(near) && Accessible(near)) pending.Push(near);
    }
    return removed;
}

Debug.Assert(AccessibleRolls("@@@\n@@@\n@@@", false) == 4);
Debug.Assert(AccessibleRolls("@@@\n@@@\n@@@", true) == 9);
Debug.Assert(AccessibleRolls("@@@@\n@@@@\n@@@@\n@@@@", true) == 4);
Debug.Assert(AccessibleRolls("@..\n.@.\n..@", true) == 3);
Debug.Assert(AccessibleRolls(".", true) == 0);
Debug.Assert(AccessibleRolls("@", false) == 1);
Console.WriteLine($"C#: {AccessibleRolls(File.ReadAllText("../input.txt"), false)}");
