using System.Text.RegularExpressions;
if (Solve("ULL\nRRDDD\nLURDL\nUUUUD", 1) != new[] { "1985", "5DB3" }[1 - 1]) throw new Exception("sample");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 1));
static string Solve(string s, int part)
{

    var board = part == 1 ? new[] { "123", "456", "789" } : new[] { "  1  ", " 234 ", "56789", " ABC ", "  D  " };
    int x = part == 1 ? 1 : 0, y = part == 1 ? 1 : 2; var code = "";
    foreach (var line in s.Trim().Split('\n')) { foreach (var c in line.TrimEnd('\r')) { var (dx, dy) = c switch { 'U' => (0, -1), 'D' => (0, 1), 'L' => (-1, 0), 'R' => (1, 0), _ => throw new FormatException("invalid direction") }; int a = x + dx, b = y + dy; if (b >= 0 && b < board.Length && a >= 0 && a < board[b].Length && board[b][a] != ' ') { x = a; y = b; } } code += board[y][x]; }
    return code;

}
