using System.Diagnostics;

static long Solve(string source, bool part2)
{
    var sections = source.Replace("\r", "").Trim().Split("\n\n");
    if (sections.Length != 2) throw new FormatException("Expected rules and updates");
    var edges = sections[0].Split('\n').Select(l => l.Split('|').Select(int.Parse).ToArray()).ToArray();
    if (edges.Any(e => e.Length != 2)) throw new FormatException("Invalid rule");
    long total = 0;
    foreach (var line in sections[1].Split('\n'))
    {
        var row = line.Split(',').Select(int.Parse).ToList();
        if (row.Count % 2 != 1 || row.Distinct().Count() != row.Count) throw new FormatException("Invalid update");
        bool valid = edges.All(e => !row.Contains(e[0]) || !row.Contains(e[1]) || row.IndexOf(e[0]) < row.IndexOf(e[1]));
        if (valid && !part2) total = checked(total + row[row.Count / 2]);
        if (!valid && part2)
        {
            var pending = row.ToList();
            var ordered = new List<int>();
            while (pending.Count > 0)
            {
                int index = pending.FindIndex(v => !edges.Any(e => e[1] == v && pending.Contains(e[0])));
                if (index < 0) throw new FormatException("Cyclic induced rules");
                ordered.Add(pending[index]);
                pending.RemoveAt(index);
            }
            total = checked(total + ordered[row.Count / 2]);
        }
    }
    return total;
}

Debug.Assert(Solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", false) == 2);
Debug.Assert(Solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", true) == 4);
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), false)}");
