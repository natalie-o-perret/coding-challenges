#nullable enable
public static class Solver
{
    static readonly (int X, int Y)[] Directions = [(0, -1), (1, 0), (0, 1), (-1, 0)];
    static (int, int) Add((int X, int Y) p, (int X, int Y) d) => (p.X + d.X, p.Y + d.Y);
    public static (HashSet<(int, int)> Scaffold, (int, int) Start, int Direction) ParseMap(string text)
    {
        var rows = text.TrimEnd('\n').Split('\n'); if (rows.Length == 0 || rows[0].Length == 0 || rows.Any(r => r.Length != rows[0].Length)) throw new Exception("Invalid map shape");
        var scaffold = new HashSet<(int, int)>(); var robots = new List<((int, int), int)>();
        for (int y = 0; y < rows.Length; y++) for (int x = 0; x < rows[y].Length; x++) { char tile = rows[y][x]; if (!".#^>v<".Contains(tile)) throw new Exception("Invalid map tile"); if (tile != '.') scaffold.Add((x, y)); int d = "^>v<".IndexOf(tile); if (d >= 0) robots.Add(((x, y), d)); }
        if (robots.Count != 1) throw new Exception("Expected one robot"); return (scaffold, robots[0].Item1, robots[0].Item2);
    }
    static (HashSet<(int, int)>, (int, int), int) Camera(long[] program) { var output = IntcodeVm.Execute(program, []); if (output.Any(n => n < 0 || n > 127)) throw new Exception("Invalid camera output"); return ParseMap(new string(output.Select(n => (char)n).ToArray())); }
    public static int Alignment(HashSet<(int X, int Y)> scaffold) => scaffold.Where(p => Directions.All(d => scaffold.Contains(Add(p, d)))).Sum(p => p.X * p.Y);
    public record Candidate(string[] Tokens, (int, int) Position, int Direction, HashSet<(int, int)> Covered);
    public record Movement(int[] Main, string[][] Routines);
    static Candidate? Apply(HashSet<(int, int)> scaffold, (int, int) p, int d, HashSet<(int, int)> visited, string[] tokens)
    {
        var covered = new HashSet<(int, int)>(visited);
        foreach (var token in tokens)
        {
            if (token is "L" or "R") { d = (d + (token == "R" ? 1 : 3)) % 4; continue; }
            if (!int.TryParse(token, out int count) || count <= 0) return null;
            for (int n = 0; n < count; n++) { p = Add(p, Directions[d]); if (!scaffold.Contains(p)) return null; covered.Add(p); }
        }
        return new(tokens, p, d, covered);
    }
    static List<Candidate> Candidates(HashSet<(int, int)> scaffold, (int, int) p, int d, HashSet<(int, int)> visited, string[] tokens)
    {
        var result = new List<Candidate>(); foreach (var (turn, change) in new[] { ("L", 3), ("R", 1) })
        {
            int direction = (d + change) % 4; var delta = Directions[direction]; var q = p; var covered = new HashSet<(int, int)>(visited); int count = 0;
            while (scaffold.Contains(Add(q, delta)))
            {
                q = Add(q, delta); count++; covered.Add(q); string[] following = [.. tokens, turn, count.ToString()]; if (string.Join(",", following).Length > 20) break;
                bool turnable = new[] { 1, 3 }.Any(t => scaffold.Contains(Add(q, Directions[(direction + t) % 4])));
                if (turnable || covered.SetEquals(scaffold)) { result.Add(new(following, q, direction, new(covered))); result.AddRange(Candidates(scaffold, q, direction, covered, following)); }
            }
        }
        return result;
    }
    static List<Candidate> GenericCandidates(HashSet<(int, int)> scaffold, (int, int) p, int d, HashSet<(int, int)> visited, string[] tokens)
    {
        var actions = new List<Candidate>();
        string last = tokens.LastOrDefault() ?? "";
        if (last != "R" && !(tokens.Length >= 2 && tokens[^1] == "L" && tokens[^2] == "L")) actions.Add(new(["L"], p, (d + 3) % 4, visited));
        if (last is not ("L" or "R")) actions.Add(new(["R"], p, (d + 1) % 4, visited));
        if (tokens.Length == 0 || last is "L" or "R")
        {
            var q = p; var covered = new HashSet<(int, int)>(visited); int count = 0;
            while (scaffold.Contains(Add(q, Directions[d]))) { q = Add(q, Directions[d]); count++; covered.Add(q); actions.Add(new([count.ToString()], q, d, new(covered))); }
        }
        var result = new List<Candidate>();
        foreach (var action in actions)
        {
            string[] following = [.. tokens, .. action.Tokens];
            if (string.Join(",", following).Length > 20) continue;
            var c = action with { Tokens = following };
            if (c.Covered.SetEquals(scaffold)) return [c];
            result.Add(c);
            var children = GenericCandidates(scaffold, c.Position, c.Direction, c.Covered, following);
            var complete = children.FirstOrDefault(child => child.Covered.SetEquals(scaffold));
            if (complete != null) return [complete];
            result.AddRange(children);
        }
        return result;
    }
    public static void Validate(HashSet<(int, int)> scaffold, (int, int) start, int direction, Movement movement)
    {
        if (movement.Main.Length == 0 || movement.Main.Length > 10 || movement.Routines.Length != 3 || movement.Main.Any(i => i < 0 || i > 2) || movement.Routines.Any(r => r.Length == 0 || string.Join(",", r).Length > 20)) throw new Exception("Invalid movement routines");
        var following = Apply(scaffold, start, direction, [start], movement.Main.SelectMany(i => movement.Routines[i]).ToArray()); if (following == null || !following.Covered.SetEquals(scaffold)) throw new Exception("Route does not cover scaffold");
    }
    public static Movement Plan(HashSet<(int, int)> scaffold, (int, int) start, int direction)
    {
        bool generic = false;
        Movement? Search((int, int) p, int d, HashSet<(int, int)> visited, string[][] routines, int[] main)
        {
            if (visited.SetEquals(scaffold) && routines.Length > 0) return new(main, Enumerable.Range(0, 3).Select(i => routines[i < routines.Length ? i : 0]).ToArray());
            if (main.Length >= 10) return null;
            for (int i = 0; i < routines.Length; i++) { var c = Apply(scaffold, p, d, visited, routines[i]); if (c != null && (c.Position != p || c.Direction != d || !c.Covered.SetEquals(visited))) { var answer = Search(c.Position, c.Direction, c.Covered, routines, [.. main, i]); if (answer != null) return answer; } }
            if (routines.Length < 3)
            {
                var options = (generic ? GenericCandidates(scaffold, p, d, visited, []) : Candidates(scaffold, p, d, visited, [])).OrderByDescending(c => c.Covered.Count).ThenByDescending(c => string.Join(",", c.Tokens).Length).ThenBy(c => string.Join(",", c.Tokens), StringComparer.Ordinal);
                foreach (var c in options) { if (routines.Any(r => r.SequenceEqual(c.Tokens)) || (c.Position == p && c.Direction == d && c.Covered.SetEquals(visited))) continue; var answer = Search(c.Position, c.Direction, c.Covered, [.. routines, c.Tokens], [.. main, routines.Length]); if (answer != null) return answer; }
            }
            return null;
        }
        var result = Search(start, direction, [start], [], []);
        if (result == null) { generic = true; result = Search(start, direction, [start], [], []); }
        if (result == null) throw new Exception("No covering route fits movement limits");
        Validate(scaffold, start, direction, result); return result;
    }
    public static string Solve(string text, int part) { var program = IntcodeVm.Parse(text); var (scaffold, start, direction) = Camera(program); if (part == 1) return Alignment(scaffold).ToString(); var m = Plan(scaffold, start, direction); var commands = string.Join(",", m.Main.Select(i => "ABC"[i])) + "\n" + string.Join("\n", m.Routines.Select(r => string.Join(",", r))) + "\nn\n"; program[0] = 2; var output = IntcodeVm.Execute(program, commands.Select(c => (long)c)); if (output.Length == 0 || output[^1] <= 255) throw new Exception("No dust output"); return output[^1].ToString(); }
    public static void SelfTest()
    {
        var sample = ParseMap("..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n");
        if (Alignment(sample.Scaffold) != 76) throw new Exception("Alignment assertion failed");
        foreach (var text in new[] { "..#\n..#\n^##\n", "##^##\n#.#.#\n#####\n", "#\n#\n^\n", ".#.\n#^#\n" }) { var (s, p, d) = ParseMap(text); Validate(s, p, d, Plan(s, p, d)); }
        var straight = ParseMap("#\n#\n^\n");
        Validate(straight.Scaffold, straight.Start, straight.Direction, new([0], [["2", "L"], ["2", "L"], ["2", "L"]]));
        var back = Apply(straight.Scaffold, straight.Start, straight.Direction, [straight.Start], ["2", "L", "L", "2"]);
        if (back == null || back.Position != straight.Start) throw new Exception("U-turn assertion failed");
    }
}
