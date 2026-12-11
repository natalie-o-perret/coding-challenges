using System.Diagnostics;

static string Solve(string source)
{
    var seen = new Dictionary<(int, string), char>();
    var identifiers = source.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
    if (identifiers.Any(id => id.Any(c => c < 'a' || c > 'z'))) throw new FormatException("invalid ID");
    foreach (var identifier in identifiers)
    {
        for (int i = 0; i < identifier.Length; i++)
        {
            string common = identifier.Remove(i, 1);
            var key = (i, common);
            if (seen.TryGetValue(key, out char old) && old != identifier[i]) return common;
            seen[key] = identifier[i];
        }
    }
    throw new InvalidOperationException("no pair differs at exactly one position");
}

Debug.Assert(Solve("abcde fghij klmno pqrst fguij axcye wvxyz") == "fgij");
Debug.Assert(Solve("abc abc axc") == "ac");
Debug.Assert(Solve("ab ba abc fghij fguij") == "fgij");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
