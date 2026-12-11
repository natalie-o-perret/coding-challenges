using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

bool IsWire(string value) => Regex.IsMatch(value, "^[a-z]+$");

void CheckOperand(string value)
{
    if (!IsWire(value) && !(Regex.IsMatch(value, "^[0-9]+$") && ushort.TryParse(value, out _)))
        throw new FormatException($"Invalid operand: {value}");
}

Dictionary<string, string[]> Parse(string source)
{
    var circuit = new Dictionary<string, string[]>();
    foreach (string line in source.Split('\n').Where(line => !string.IsNullOrWhiteSpace(line)))
    {
        string[] tokens = line.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries);
        if (tokens.Length < 3 || tokens[^2] != "->" || !IsWire(tokens[^1]))
            throw new FormatException($"Invalid instruction: {line}");
        string[] expression = tokens[..^2];
        if (expression.Length == 1) CheckOperand(expression[0]);
        else if (expression.Length == 2 && expression[0] == "NOT") CheckOperand(expression[1]);
        else if (expression.Length == 3 && new[] { "AND", "OR", "LSHIFT", "RSHIFT" }.Contains(expression[1]))
        {
            CheckOperand(expression[0]);
            CheckOperand(expression[2]);
        }
        else throw new FormatException($"Invalid expression: {line}");
        if (!circuit.TryAdd(tokens[^1], expression)) throw new FormatException($"Duplicate wire: {tokens[^1]}");
    }
    return circuit;
}

Dictionary<string, int> Evaluate(Dictionary<string, string[]> circuit)
{
    var cache = new Dictionary<string, int>();
    var visiting = new HashSet<string>();
    int Resolve(string wire)
    {
        if (ushort.TryParse(wire, out ushort literal)) return literal;
        if (cache.TryGetValue(wire, out int cached)) return cached;
        if (!circuit.TryGetValue(wire, out string[]? expression)) throw new FormatException($"Missing wire: {wire}");
        if (!visiting.Add(wire)) throw new FormatException($"Circuit cycle at {wire}");
        int value;
        if (expression.Length == 1) value = Resolve(expression[0]);
        else if (expression.Length == 2) value = ~Resolve(expression[1]);
        else
        {
            int left = Resolve(expression[0]), right = Resolve(expression[2]);
            value = expression[1] switch
            {
                "AND" => left & right,
                "OR" => left | right,
                "LSHIFT" => right >= 16 ? 0 : left << right,
                "RSHIFT" => right >= 16 ? 0 : left >> right,
                _ => throw new FormatException("Invalid operation")
            };
        }
        visiting.Remove(wire);
        cache[wire] = value & 65535;
        return cache[wire];
    }
    foreach (string wire in circuit.Keys) Resolve(wire);
    return cache;
}

int Solve(string source)
{
    var circuit = Parse(source);
    int first = Evaluate(circuit)["a"];
    circuit["b"] = new[] { first.ToString() };
    return Evaluate(circuit)["a"];
}

void Check(bool condition)
{
    if (!condition) throw new Exception("Self-check failed");
}

var sample = Evaluate(Parse("123 -> x\n456 -> y\nx AND y -> d\nx OR y -> e\nx LSHIFT 2 -> f\ny RSHIFT 2 -> g\nNOT x -> h\nNOT y -> i"));
Check(new[] { "d", "e", "f", "g", "h", "i" }.Select(wire => sample[wire]).SequenceEqual(new[] { 72, 507, 492, 114, 65412, 65079 }));
Check(Solve("b LSHIFT 1 -> a\n1 -> b") == 4);
Check(Solve("65535 LSHIFT 1 -> a") == 65534);
Check(Solve("1 LSHIFT 16 -> a") == 0);
Check(Solve("NOT 65535 -> a") == 0);

Console.WriteLine($"C#: {Solve(File.ReadAllText("../input.txt"))}");
