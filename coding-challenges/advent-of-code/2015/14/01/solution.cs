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

static long WinningDistance((long Speed, long Flying, long Resting)[] racers, long seconds)
{
    if (
        seconds < 0
        || racers.Length == 0
        || racers.Any(r => r.Speed < 0 || r.Flying <= 0 || r.Resting < 0)
    )
        throw new ArgumentException("Invalid race");
    return racers.Max(r => Distance(r, seconds));
}

static void Check(bool condition)
{
    if (!condition)
        throw new Exception("Assertion failed");
}

var sample = Parse(
    "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."
);
Check(WinningDistance(sample, 1000) == 1120);
Check(WinningDistance(sample, 2503) == 2660);
Check(WinningDistance(sample, 0) == 0);
Check(Distance(sample[0], 10) == 140 && Distance(sample[0], 137) == 140);
Check(WinningDistance([(2, 1, 0)], 3) == 6);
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
        WinningDistance(racers, seconds);
    }
    catch (ArgumentException)
    {
        rejected = true;
    }
    Check(rejected);
}

Console.WriteLine($"C#: {WinningDistance(Parse(File.ReadAllText("../input.txt")), 2503)}");
