using System.Numerics;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        BigInteger total = 0;
        var answers = new HashSet<char>();
        int people = 0;
        foreach (var line in text.Replace("\r\n", "\n").Split('\n').Append(""))
        {
            if (line == "")
            {
                if (people > 0) total += answers.Count;
                answers.Clear();
                people = 0;
            }
            else
            {
                if (line.Any(c => c < 'a' || c > 'z')) throw new FormatException("Invalid questionnaire");
                if (part == 1 || people == 0) answers.UnionWith(line);
                else answers.IntersectWith(line);
                people++;
            }
        }
        return total;
    }
}
