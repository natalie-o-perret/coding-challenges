using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

public static class Solver
{
    public static string Solve(string source, int part)
    {
        var foods = new List<string[]>(); var candidates = new SortedDictionary<string, HashSet<string>>(StringComparer.Ordinal);
        foreach (var line in source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n'))
        {
            var match = Regex.Match(line, @"^([a-z]+(?: [a-z]+)*) \(contains ([a-z]+(?:, [a-z]+)*)\)$");
            if (!match.Success) throw new FormatException("Invalid food");
            var ingredients = match.Groups[1].Value.Split(' '); var allergens = match.Groups[2].Value.Split(", ");
            if (ingredients.Distinct().Count() != ingredients.Length || allergens.Distinct().Count() != allergens.Length) throw new FormatException("Duplicate food entry");
            foods.Add(ingredients);
            foreach (string a in allergens) if (candidates.TryGetValue(a, out var set)) set.IntersectWith(ingredients); else candidates[a] = ingredients.ToHashSet();
        }
        var solutions = new List<Dictionary<string, string>>(); var mapping = new Dictionary<string, string>(); var used = new HashSet<string>();
        void Search()
        {
            if (mapping.Count == candidates.Count) { solutions.Add(new(mapping)); return; }
            string a = candidates.Keys.Where(a => !mapping.ContainsKey(a)).MinBy(a => candidates[a].Count(i => !used.Contains(i)))!;
            foreach (string i in candidates[a].Where(i => !used.Contains(i)))
            {
                mapping[a] = i; used.Add(i); Search(); mapping.Remove(a); used.Remove(i);
                if (solutions.Count > 1) return;
            }
        }
        Search();
        if (solutions.Count != 1) throw new FormatException("Allergen bijection missing or ambiguous");
        mapping = solutions[0];
        return part == 2 ? string.Join(",", candidates.Keys.Select(a => mapping[a])) : foods.SelectMany(f => f).Count(i => !mapping.ContainsValue(i)).ToString();
    }
    public static void Check()
    {
        string text = "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)";
        if (Solve(text, 1) != "5" || Solve(text, 2) != "mxmxvkd,sqjhc,fvjkl") throw new Exception("Self-check failed");
    }
}
