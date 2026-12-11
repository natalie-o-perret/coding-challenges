using System.Text.RegularExpressions;
if (Solve("aaaaa-bbb-z-y-x-123[abxyz]\na-b-c-d-e-f-g-h-987[abcde]\nnot-a-real-room-404[oarel]\ntotally-real-room-200[decoy]\nmnqsgonkd-naidbs-rsnqzfd-1[ndsqa]", 2) != new[] { "1515", "1" }[2 - 1]) throw new Exception("sample");
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt"), 2));
static string Solve(string s, int part)
{

    long total = 0; int? found = null;
    foreach (var line in s.Trim().Split('\n')) { var m = Regex.Match(line.TrimEnd('\r'), @"^([a-z-]+)-([0-9]+)\[([a-z]{5})\]$"); if (!m.Success) throw new FormatException("invalid room"); var name = m.Groups[1].Value; var id = int.Parse(m.Groups[2].Value); var checksum = new string(name.Where(c => c != '-').GroupBy(c => c).OrderByDescending(g => g.Count()).ThenBy(g => g.Key).Take(5).Select(g => g.Key).ToArray()); if (checksum != m.Groups[3].Value) continue; total += id; var decoded = new string(name.Select(c => c == '-' ? ' ' : (char)('a' + (c - 'a' + id % 26) % 26)).ToArray()); if (decoded == "northpole object storage") found = id; }
    return (part == 1 ? total : found ?? throw new InvalidOperationException("northpole room missing")).ToString();

}
