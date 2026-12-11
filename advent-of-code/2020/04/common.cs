using System.Numerics;
using System.Text.RegularExpressions;

public static class Day
{
    public static BigInteger Solve(string text, int part)
    {
        string[] required = ["byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"];
        bool Year(string s, int lo, int hi) => Regex.IsMatch(s, @"^[0-9]{4}$") && int.Parse(s) >= lo && int.Parse(s) <= hi;
        bool Valid(Dictionary<string, string> p)
        {
            var h = Regex.Match(p["hgt"], @"^([0-9]+)(cm|in)$");
            if (!h.Success) return false;
            var n = BigInteger.Parse(h.Groups[1].Value);
            bool height = h.Groups[2].Value == "cm" ? n >= 150 && n <= 193 : n >= 59 && n <= 76;
            return Year(p["byr"], 1920, 2002) && Year(p["iyr"], 2010, 2020) && Year(p["eyr"], 2020, 2030)
                && height && Regex.IsMatch(p["hcl"], @"^#[0-9a-f]{6}$")
                && new[] { "amb", "blu", "brn", "gry", "grn", "hzl", "oth" }.Contains(p["ecl"])
                && Regex.IsMatch(p["pid"], @"^[0-9]{9}$");
        }
        BigInteger total = 0;
        foreach (var block in Regex.Split(text.Replace("\r\n", "\n").Trim(), @"\n\s*\n"))
        {
            var p = new Dictionary<string, string>();
            foreach (var token in Regex.Split(block, @"\s+").Where(t => t != ""))
            {
                var kv = token.Split(':');
                if (kv.Length != 2 || kv[1] == "" || (!required.Contains(kv[0]) && kv[0] != "cid") || !p.TryAdd(kv[0], kv[1])) throw new FormatException("Invalid or duplicate field");
            }
            if (required.All(p.ContainsKey) && (part == 1 || Valid(p))) total++;
        }
        return total;
    }
}
