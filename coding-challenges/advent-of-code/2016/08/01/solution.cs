using System.Text.RegularExpressions;
if (Solve("rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1", 1) != new[] { "6", "....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n.................................................." }[1 - 1]) throw new Exception("sample");
var small = Display("rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1", 7, 3); var smallRows = new[] { ".#..#.#", "#.#....", ".#....." }; for (int y = 0; y < 3; y++) for (int x = 0; x < 7; x++) if (small[y, x] != (smallRows[y][x] == '#')) throw new Exception("small display");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 1));
static string Solve(string s, int part)
{

    var p = Display(s, 50, 6); return part == 1 ? p.Cast<bool>().Count(b => b).ToString() : string.Join("\n", Enumerable.Range(0, 6).Select(y => new string(Enumerable.Range(0, 50).Select(x => p[y, x] ? '#' : '.').ToArray())));

}
static bool[,] Display(string s, int w, int h) { var p = new bool[h, w]; foreach (var raw in s.Trim().Split('\n')) { var line = raw.TrimEnd('\r'); var rect = Regex.Match(line, @"^rect ([0-9]+)x([0-9]+)$"); var rotate = Regex.Match(line, @"^rotate (row y|column x)=([0-9]+) by ([0-9]+)$"); if (rect.Success) { int a = int.Parse(rect.Groups[1].Value), b = int.Parse(rect.Groups[2].Value); if (a > w || b > h) throw new FormatException("rectangle bounds"); for (int y = 0; y < b; y++) for (int x = 0; x < a; x++) p[y, x] = true; } else if (rotate.Success) { int a = int.Parse(rotate.Groups[2].Value), b = int.Parse(rotate.Groups[3].Value); var old = (bool[,])p.Clone(); if (rotate.Groups[1].Value == "row y") { if (a >= h) throw new FormatException("row bounds"); for (int x = 0; x < w; x++) p[a, (x + b % w) % w] = old[a, x]; } else { if (a >= w) throw new FormatException("column bounds"); for (int y = 0; y < h; y++) p[(y + b % h) % h, a] = old[y, a]; } } else throw new FormatException("invalid instruction"); } return p; }
