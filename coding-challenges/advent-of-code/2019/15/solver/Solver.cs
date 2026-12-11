public static class Solver
{
    static readonly (int X, int Y)[] Directions = [(0, -1), (0, 1), (-1, 0), (1, 0)];
    static (IntcodeVm, int) Move(IntcodeVm original, int command) { var vm = original.Copy(); vm.Inputs.Enqueue(command); var ev = vm.Run(); if (ev.State != VmState.Output || ev.Value < 0 || ev.Value > 2) throw new Exception("Invalid droid response"); if (vm.Run().State != VmState.Blocked) throw new Exception("Droid did not wait for command"); return (vm, (int)ev.Value); }
    public static (Dictionary<(int, int), int> Tiles, (int, int) Oxygen, int Distance) Explore(IEnumerable<long> program)
    {
        var tiles = new Dictionary<(int, int), int> { { (0, 0), 1 } }; var queue = new Queue<((int, int), IntcodeVm, int)>(); queue.Enqueue(((0, 0), new(program), 0)); (int, int)? oxygen = null; int distance = 0;
        while (queue.TryDequeue(out var state)) { var ((x, y), vm, steps) = state; for (int k = 0; k < 4; k++) { var p = (x + Directions[k].X, y + Directions[k].Y); if (tiles.ContainsKey(p)) continue; var (next, status) = Move(vm, k + 1); tiles[p] = status; if (status != 0) queue.Enqueue((p, next, steps + 1)); if (status == 2) { if (oxygen != null) throw new Exception("Multiple oxygen systems"); oxygen = p; distance = steps + 1; } } }
        return (tiles, oxygen ?? throw new Exception("No oxygen system"), distance);
    }
    public static int Fill(Dictionary<(int, int), int> tiles, (int, int) oxygen) { var seen = new HashSet<(int, int)> { oxygen }; var queue = new Queue<((int, int), int)>(); queue.Enqueue((oxygen, 0)); int longest = 0; while (queue.TryDequeue(out var state)) { var ((x, y), steps) = state; longest = Math.Max(longest, steps); foreach (var (dx, dy) in Directions) { var p = (x + dx, y + dy); if (tiles.GetValueOrDefault(p) != 0 && seen.Add(p)) queue.Enqueue((p, steps + 1)); } } return longest; }
    public static string Solve(string text, int part) { var (tiles, oxygen, distance) = Explore(IntcodeVm.Parse(text)); return (part == 1 ? distance : Fill(tiles, oxygen)).ToString(); }
    public static void SelfTest() { var (tiles, oxygen, distance) = Explore([3, 200, 1008, 201, 0, 202, 1005, 202, 21, 1008, 200, 2, 202, 1005, 202, 42, 104, 0, 1105, 1, 0, 1008, 200, 1, 202, 1005, 202, 33, 104, 0, 1105, 1, 0, 1101, 1, 0, 201, 104, 2, 1105, 1, 0, 1101, 0, 0, 201, 104, 1, 1105, 1, 0]); if (distance != 1 || oxygen != (0, -1) || tiles.Count != 8 || Fill(tiles, oxygen) != 1) throw new Exception("Droid assertion failed"); }
}
