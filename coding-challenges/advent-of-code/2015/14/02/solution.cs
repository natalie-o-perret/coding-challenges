using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

static (long Speed, long Flying, long Resting)[] Parse(string source) =>
    source
        .Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
        .Select(line =>
        {
            var m = Regex.Match(
                line,
                @"^\S+ can fly (\d+) km/s for (\d+) seconds, but then must rest for (\d+) seconds\.$"
            );
            if (!m.Success)
                throw new ArgumentException("Invalid reindeer");
            return (
                long.Parse(m.Groups[1].Value),
                long.Parse(m.Groups[2].Value),
                long.Parse(m.Groups[3].Value)
            );
        })
        .ToArray();

static long Distance((long Speed, long Flying, long Resting) racer, long seconds) =>
    racer.Speed
    * (
        seconds / (racer.Flying + racer.Resting) * racer.Flying
        + Math.Min(racer.Flying, seconds % (racer.Flying + racer.Resting))
    );

static long[] RacePoints((long Speed, long Flying, long Resting)[] racers, long seconds)
{
    if (
        seconds < 0
        || racers.Length == 0
        || racers.Any(r => r.Speed < 0 || r.Flying <= 0 || r.Resting < 0)
    )
        throw new ArgumentException("Invalid race");
    var points = new long[racers.Length];
    for (long second = 1; second <= seconds; second++)
    {
        var distances = racers.Select(r => Distance(r, second)).ToArray();
        long lead = distances.Max();
        for (int i = 0; i < racers.Length; i++)
            if (distances[i] == lead)
                points[i]++;
    }
    return points;
}

static void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}

var sample = Parse(
    "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."
);
Check(RacePoints(sample, 1000).SequenceEqual(new long[] { 312, 689 }));
Check(RacePoints(sample, 2503).SequenceEqual(new long[] { 945, 1564 }));
Check(RacePoints(sample, 0).SequenceEqual(new long[] { 0, 0 }));
Check(RacePoints([(2, 1, 1), (2, 1, 1)], 5).SequenceEqual(new long[] { 5, 5 }));
foreach (
    var (racers, seconds) in new[]
    {
        (Array.Empty<(long, long, long)>(), 1L),
        (sample, -1L),
        (new[] { (1L, 0L, 1L) }, 1L),
    }
)
{
    bool rejected = false;
    try
    {
        RacePoints(racers, seconds);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}

Console.WriteLine($"C#: {RacePoints(Parse(File.ReadAllText("../input.txt")), 2503).Max()}");
