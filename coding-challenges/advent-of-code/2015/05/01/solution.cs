using System;
using System.IO;
using System.Linq;

static bool IsNice(string s)
{
    int vowels = s.Count(c => "aeiou".Contains(c));
    bool hasDouble = s.Zip(s.Skip(1)).Any(pair => pair.First == pair.Second);
    bool hasForbidden = new[] { "ab", "cd", "pq", "xy" }
        .Any(pair => s.Contains(pair, StringComparison.Ordinal));
    return vowels >= 3 && hasDouble && !hasForbidden;
}

foreach (var (text, expected) in new[]
{
    ("ugknbfddgicrmopn", true),
    ("aaa", true),
    ("jchzalrnumimnmhp", false),
    ("haegwjzuvuyypxyu", false),
    ("dvszwmarrgswjxmb", false),
    ("", false),
    ("a", false),
    ("aa", false),
    ("aei", false),
    ("aeixx", true),
    ("aaab", false),
    ("aaacd", false),
    ("aaapq", false),
    ("aaaxy", false),
})
{
    if (IsNice(text) != expected)
        throw new InvalidOperationException($"Unexpected result for '{text}'.");
}

string inputPath = Path.Combine("..", "input.txt");
int result = File.ReadAllLines(inputPath).Count(IsNice);
Console.WriteLine($"C#: {result}");
