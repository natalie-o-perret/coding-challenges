using System.Text.RegularExpressions;
if (Solve("abba[mnop]qrst\nabcd[bddb]xyyx\naaaa[qwer]tyui\nioxxoj[asdfgh]zxcvbn\naba[bab]xyz\nxyx[xyx]xyx\naaa[kek]eke\nzazbz[bzb]cdb", 2) != new[] { "2", "3" }[2 - 1]) throw new Exception("sample");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
static string Solve(string s, int part)
{

    int count = 0;
    foreach (var raw in s.Trim().Split('\n')) { var line = raw.TrimEnd('\r'); if (!Regex.IsMatch(line, @"^[a-z]+(\[[a-z]+\][a-z]+)*$")) throw new FormatException("invalid address"); var chunks = Regex.Split(line, @"[\[\]]"); bool outside = false, inside = false; var abas = new HashSet<string>(); var babs = new HashSet<string>(); for (int k = 0; k < chunks.Length; k++) { var c = chunks[k]; for (int i = 0; i + 3 < c.Length; i++) if (c[i] == c[i + 3] && c[i + 1] == c[i + 2] && c[i] != c[i + 1]) { if (k % 2 == 0) outside = true; else inside = true; } for (int i = 0; i + 2 < c.Length; i++) if (c[i] == c[i + 2] && c[i] != c[i + 1]) { if (k % 2 == 0) abas.Add(c.Substring(i, 3)); else babs.Add(new string(new[] { c[i + 1], c[i], c[i + 1] })); } } if (part == 1 ? outside && !inside : abas.Overlaps(babs)) count++; }
    return count.ToString();

}
