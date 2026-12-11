static int RecipesBefore(string text)
{
    if (text.Length == 0 || text.Any(c => c < '0' || c > '9'))
        throw new ArgumentException("Expected digits");
    byte[] target = text.Select(c => (byte)(c - '0')).ToArray();
    var scores = new List<byte> { 3, 7 };
    bool Matches(int start)
    {
        if (start < 0 || start + target.Length > scores.Count)
            return false;
        for (int i = target.Length - 1; i >= 0; i--)
            if (scores[start + i] != target[i])
                return false;
        return true;
    }
    for (int i = 0; i < 2; i++)
        if (Matches(i))
            return i;
    int a = 0,
        b = 1;
    while (true)
    {
        int total = scores[a] + scores[b];
        if (total >= 10)
        {
            scores.Add(1);
            if (Matches(scores.Count - target.Length))
                return scores.Count - target.Length;
        }
        scores.Add((byte)(total % 10));
        if (Matches(scores.Count - target.Length))
            return scores.Count - target.Length;
        a = (a + scores[a] + 1) % scores.Count;
        b = (b + scores[b] + 1) % scores.Count;
    }
}
static int Solve(string source) => RecipesBefore(source.Trim());
foreach (
    var (text, expected) in new[]
    {
        ("3", 0),
        ("7", 1),
        ("37", 0),
        ("1", 2),
        ("10", 2),
        ("51589", 9),
        ("01245", 5),
        ("59414", 2018),
    }
)
    if (Solve(text) != expected)
        throw new Exception("Recipe assertion failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
