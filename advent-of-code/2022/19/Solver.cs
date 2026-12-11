using System.Text.RegularExpressions;
namespace AoC2022;

public static class Day19
{
    public static int Geodes(int[][] costs, int minutes)
    {
        var max = Enumerable.Range(0, 3).Select(r => costs.Max(c => c[r])).ToArray();
        var memo = new Dictionary<(int, int, int, int, int, int, int, int), int>();
        int Search(int t, int[] stock, int[] robots)
        {
            if (t == 0) return 0;
            stock = Enumerable.Range(0, 3).Select(r => Math.Min(stock[r], Math.Max(0, max[r] * t - robots[r] * (t - 1)))).ToArray();
            var key = (t, stock[0], stock[1], stock[2], robots[0], robots[1], robots[2], robots[3]);
            if (memo.TryGetValue(key, out int cached)) return cached;
            int best = robots[3] * t;
            for (int type = 3; type >= 0; type--)
            {
                if (type < 3 && robots[type] >= max[type]) continue;
                int wait = 0; bool possible = true;
                for (int r = 0; r < 3; r++) if (costs[type][r] > stock[r])
                { if (robots[r] == 0) { possible = false; break; } wait = Math.Max(wait, (costs[type][r] - stock[r] + robots[r] - 1) / robots[r]); }
                int elapsed = wait + 1, left = t - elapsed;
                if (!possible || left <= 0) continue;
                int[] nextRobots = (int[])robots.Clone(); nextRobots[type]++;
                if (robots[3] * elapsed + nextRobots[3] * left + left * (left - 1) / 2 <= best) continue;
                int[] nextStock = Enumerable.Range(0, 3).Select(r => stock[r] + robots[r] * elapsed - costs[type][r]).ToArray();
                best = Math.Max(best, robots[3] * elapsed + Search(left, nextStock, nextRobots));
            }
            memo[key] = best; return best;
        }
        return Search(minutes, [0, 0, 0], [1, 0, 0, 0]);
    }
    public static long Solve(string input, int part)
    {
        var plans = input.Split('\n', StringSplitOptions.RemoveEmptyEntries).Select(l => Regex.Matches(l, @"\d+").Select(m => int.Parse(m.Value)).ToArray()).ToArray();
        long answer = part == 1 ? 0 : 1;
        foreach (var n in plans.Take(part == 1 ? plans.Length : 3))
        {
            if (n.Length != 7) throw new FormatException();
            int g = Geodes([[n[1], 0, 0], [n[2], 0, 0], [n[3], n[4], 0], [n[5], 0, n[6]]], part == 1 ? 24 : 32);
            answer = part == 1 ? answer + n[0] * g : answer * g;
        }
        return answer;
    }
}
