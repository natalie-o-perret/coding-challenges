using System;
using System.IO;
using System.Linq;

(long Total, long Minimum) Solve(string source, int target)
{
    var capacities = source
        .Split('\n')
        .Select(line => line.Trim())
        .Where(line => line.Length > 0)
        .Select(int.Parse)
        .ToArray();
    if (target < 0 || capacities.Any(value => value < 0))
        throw new FormatException("Capacities and target must be nonnegative");
    var counts = new long[capacities.Length + 1];
    void Visit(int index, int remaining, int used)
    {
        if (index == capacities.Length)
        {
            if (remaining == 0)
                counts[used]++;
            return;
        }
        Visit(index + 1, remaining, used);
        if (capacities[index] <= remaining)
            Visit(index + 1, remaining - capacities[index], used + 1);
    }
    Visit(0, target, 0);
    return (counts.Sum(), counts.FirstOrDefault(count => count > 0));
}

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Self-check failed");
}

Check(Solve("20\n15\n10\n5\n5", 25) == (4L, 3L));
Check(Solve("100\n50\n50\n75\n75\n150", 150) == (4L, 1L));
Check(Solve("5\n5", 5) == (2L, 2L));
Check(Solve("5", 6) == (0L, 0L));
Check(Solve("", 0) == (1L, 1L));
Check(Solve("0", 0) == (2L, 1L));
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"), 150).Minimum}");
