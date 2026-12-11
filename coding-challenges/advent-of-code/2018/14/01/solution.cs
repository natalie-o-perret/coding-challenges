static string RecipesAfter(int count)
{
    if (count < 0)
        throw new ArgumentException("Negative recipe count");
    var scores = new List<byte> { 3, 7 };
    int a = 0,
        b = 1;
    while (scores.Count < checked(count + 10))
    {
        int total = scores[a] + scores[b];
        if (total >= 10)
            scores.Add(1);
        scores.Add((byte)(total % 10));
        a = (a + scores[a] + 1) % scores.Count;
        b = (b + scores[b] + 1) % scores.Count;
    }
    return string.Concat(scores.Skip(count).Take(10));
}
static string Solve(string source)
{
    var text = source.Trim();
    if (text.Length == 0 || text.Any(c => c < '0' || c > '9'))
        throw new ArgumentException("Expected digits");
    return RecipesAfter(int.Parse(text));
}
if (
    RecipesAfter(0) != "3710101245"
    || RecipesAfter(9) != "5158916779"
    || RecipesAfter(5) != "0124515891"
    || RecipesAfter(2018) != "5941429882"
)
    throw new Exception("Recipe assertions failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
