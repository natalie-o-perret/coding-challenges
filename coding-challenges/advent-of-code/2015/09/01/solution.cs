using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

long ShortestRoute(string source)
{
    var edges = new Dictionary<(string, string), long>();
    var cities = new HashSet<string>();
    foreach (string line in source.Trim().Split('\n', StringSplitOptions.RemoveEmptyEntries))
    {
        string[] fields = line.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
        if (
            fields.Length != 5
            || fields[1] != "to"
            || fields[3] != "="
            || !long.TryParse(fields[4], out long distance)
            || distance < 0
        )
            throw new ArgumentException("Invalid route");
        edges[(fields[0], fields[2])] = edges[(fields[2], fields[0])] = distance;
        cities.Add(fields[0]);
        cities.Add(fields[2]);
    }
    long? Walk(string current, string[] remaining)
    {
        if (remaining.Length == 0)
            return 0;
        long? best = null;
        foreach (string next in remaining)
        {
            if (!edges.TryGetValue((current, next), out long distance))
                continue;
            long? rest = Walk(next, remaining.Where(city => city != next).ToArray());
            if (rest is not null)
            {
                long total = checked(distance + rest.Value);
                best = best is null ? total : Math.Min(best.Value, total);
            }
        }
        return best;
    }
    long? answer = null;
    foreach (string start in cities)
    {
        long? distance = Walk(start, cities.Where(city => city != start).ToArray());
        if (distance is not null)
            answer = answer is null ? distance : Math.Min(answer.Value, distance.Value);
    }
    return answer ?? throw new ArgumentException("No full route");
}

void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}

Check(
    ShortestRoute("London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141") == 605
);
Check(ShortestRoute("A to B = 1\nA to C = 1\nB to C = 9") == 2);
Check(ShortestRoute("A to B = 0\nB to C = 5") == 5);
Check(ShortestRoute("A to B = 0") == 0);
foreach (string invalid in new[] { "", "A to B = 1\nC to D = 2", "A to B = -1", "A B 1" })
{
    bool rejected = false;
    try
    {
        ShortestRoute(invalid);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}

Console.WriteLine($"C#: {ShortestRoute(File.ReadAllText("../input.txt"))}");
