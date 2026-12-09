using System.Globalization;
using System.Text.RegularExpressions;

public static class Guards
{
    public const string Sample =
        "[1518-11-03 00:09] wakes up\n[1518-11-01 00:00] Guard #10 begins shift\n[1518-11-01 00:05] falls asleep\n[1518-11-01 00:07] wakes up\n[1518-11-02 00:00] Guard #99 begins shift\n[1518-11-02 00:08] falls asleep\n[1518-11-02 00:09] wakes up\n[1518-11-03 00:00] Guard #99 begins shift\n[1518-11-03 00:08] falls asleep";

    public static long Solve(string source, int part)
    {
        var events = source
            .Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .Select(l =>
            {
                var m = Regex.Match(
                    l,
                    @"^\[([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2})\] (.+)$"
                );
                if (!m.Success)
                    throw new FormatException("Invalid event");
                return (
                    Time: DateTime.ParseExact(
                        m.Groups[1].Value,
                        "yyyy-MM-dd HH:mm",
                        CultureInfo.InvariantCulture
                    ),
                    Event: m.Groups[2].Value
                );
            })
            .OrderBy(e => e.Time)
            .ToArray();
        if (events.Length == 0 || events.Select(e => e.Time).Distinct().Count() != events.Length)
            throw new FormatException("Expected distinct timestamps");
        var counts = new SortedDictionary<long, long[]>();
        long guard = 0;
        DateTime? asleep = null;
        foreach (var (time, ev) in events)
        {
            var m = Regex.Match(ev, @"^Guard #([0-9]+) begins shift$");
            if (m.Success)
            {
                var id = long.Parse(m.Groups[1].Value);
                if (asleep != null || id <= 0 || id > 1000000000)
                    throw new FormatException("Invalid shift transition");
                guard = id;
                if (!counts.ContainsKey(guard))
                    counts[guard] = new long[60];
            }
            else if (ev == "falls asleep")
            {
                if (guard == 0 || asleep != null || time.Hour != 0)
                    throw new FormatException("Invalid sleep transition");
                asleep = time;
            }
            else if (ev == "wakes up")
            {
                if (asleep == null || time.Hour != 0 || time.Date != asleep.Value.Date)
                    throw new FormatException("Invalid wake transition");
                for (var minute = asleep.Value.Minute; minute < time.Minute; minute++)
                    counts[guard][minute]++;
                asleep = null;
            }
            else
                throw new FormatException("Invalid event");
        }
        if (asleep != null)
            throw new FormatException("Unfinished sleep");
        if (part == 1)
        {
            var g = counts.OrderByDescending(k => k.Value.Sum()).ThenBy(k => k.Key).First();
            var minute = Enumerable.Range(0, 60).OrderByDescending(m => g.Value[m]).First();
            return g.Key * minute;
        }
        var best = counts
            .SelectMany(g =>
                Enumerable.Range(0, 60).Select(m => (Count: g.Value[m], Guard: g.Key, Minute: m))
            )
            .OrderByDescending(x => x.Count)
            .ThenBy(x => x.Guard)
            .ThenBy(x => x.Minute)
            .First();
        return best.Guard * best.Minute;
    }
}
