#:property CheckForOverflowUnderflow=true
using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;
static void Require(bool condition) { if (!condition) throw new Exception("invalid input or failed assertion"); }
static string Solve(string source, int part)
{
    long n = long.Parse(source.Trim()); Require(n > 0); if (part == 1) { long r = 0; while (checked((2 * r + 1) * (2 * r + 1)) < n) r++; return (r == 0 ? 0 : r + Math.Abs(((2 * r + 1) * (2 * r + 1) - n) % (2 * r) - r)).ToString(); }
    var cells = new Dictionary<(int, int), long> { { (0, 0), 1 } }; int x = 0, y = 0, length = 1; var directions = new[] { (1, 0), (0, 1), (-1, 0), (0, -1) }; while (true) for (int d = 0; d < 4; d++) { var (dx, dy) = directions[d]; for (int k = 0; k < length; k++) { x += dx; y += dy; long sum = 0; for (int ox = -1; ox <= 1; ox++) for (int oy = -1; oy <= 1; oy++) sum = checked(sum + cells.GetValueOrDefault((x + ox, y + oy))); if (sum > n) return sum.ToString(); cells[(x, y)] = sum; } if (d % 2 == 1) length++; }
}
Require(Solve("1", 2) == "2");
Require(Solve("12", 2) == "23");
Require(Solve("23", 2) == "25");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
