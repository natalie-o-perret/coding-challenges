using System;
using System.Linq;
public static class Puzzle
{
    public static string Decode(string text, int width, int height, int part)
    {
        text = text.Trim(); int size = width * height;
        if (text.Length == 0 || text.Length % size != 0 || text.Any(c => c < '0' || c > '9')) throw new ArgumentException("invalid image");
        var layers = text.Chunk(size).ToArray();
        if (part == 1) { var layer = layers.MinBy(l => l.Count(c => c == '0'))!; return (layer.Count(c => c == '1') * layer.Count(c => c == '2')).ToString(); }
        var pixels = Enumerable.Range(0, size).Select(i =>
        {
            char pixel = layers.Select(l => l[i]).FirstOrDefault(c => c != '2', '2');
            return pixel switch { '1' => '#', '0' or '2' => ' ', _ => throw new ArgumentException("invalid visible pixel") };
        }).ToArray();
        return string.Join("\n", pixels.Chunk(width).Select(row => new string(row)));
    }
    public static string Solve(string text, int part) => Decode(text, 25, 6, part);
    public static bool Check() => Decode("123456789012", 3, 2, 1) == "1" && Decode("0222112222120000", 2, 2, 2) == " #\n# ";
}
