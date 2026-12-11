using System.Text.RegularExpressions;

static long HighScore(int players, int last)
{
    if (players <= 0 || last < 0)
        throw new ArgumentException("Invalid game");
    var before = new int[checked(last + 1)];
    var after = new int[last + 1];
    var scores = new long[players];
    int current = 0;
    for (int marble = 1; marble <= last; marble++)
    {
        if (marble % 23 != 0)
        {
            int left = after[current],
                right = after[left];
            before[marble] = left;
            after[marble] = right;
            after[left] = before[right] = marble;
            current = marble;
        }
        else
        {
            for (int i = 0; i < 7; i++)
                current = before[current];
            scores[(marble - 1) % players] = checked(
                scores[(marble - 1) % players] + marble + current
            );
            after[before[current]] = after[current];
            before[after[current]] = before[current];
            current = after[current];
        }
    }
    return scores.Max();
}
static long Solve(string source)
{
    var m = Regex.Match(source.Trim(), @"\A(\d+) players; last marble is worth (\d+) points\z");
    if (!m.Success)
        throw new ArgumentException("Invalid marble game");
    return HighScore(int.Parse(m.Groups[1].Value), checked(int.Parse(m.Groups[2].Value) * 100));
}
if (
    HighScore(9, 25) != 32
    || HighScore(10, 1618) != 8317
    || HighScore(13, 7999) != 146373
    || Solve("9 players; last marble is worth 25 points") != 22563
)
    throw new Exception("Marble assertions failed");
Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
