using System;
using System.IO;
using System.Linq;
using System.Collections.Generic;

static int Checksum(string source)
{
    var rows = source.Split('\n').Select(x => x.Trim()).Where(x => x != "").ToArray();
    string Field(string line, string prefix, string suffix)
    {
        if (!line.StartsWith(prefix, StringComparison.Ordinal) || !line.EndsWith(suffix, StringComparison.Ordinal)) throw new FormatException("Invalid blueprint");
        return line.Substring(prefix.Length, line.Length - prefix.Length - suffix.Length);
    }
    if (rows.Length < 2 || (rows.Length - 2) % 9 != 0) throw new FormatException("Invalid blocks");
    string state = Field(rows[0], "Begin in state ", "."); long steps = long.Parse(Field(rows[1], "Perform a diagnostic checksum after ", " steps."));
    if (steps < 0) throw new FormatException("Negative steps");
    var rules = new Dictionary<string, (bool Write, int Direction, string Next)[]>();
    for (int offset = 2; offset < rows.Length; offset += 9)
    {
        string name = Field(rows[offset], "In state ", ":"); if (name == "") throw new FormatException("Empty state");
        var branches = new (bool, int, string)[2];
        for (int value = 0; value < 2; value++)
        {
            int i = offset + 1 + 4 * value; if (rows[i] != $"If the current value is {value}:") throw new FormatException("Invalid branch");
            bool write = Field(rows[i + 1], "- Write the value ", ".") switch { "0" => false, "1" => true, _ => throw new FormatException("Invalid write") };
            int direction = Field(rows[i + 2], "- Move one slot to the ", ".") switch { "left" => -1, "right" => 1, _ => throw new FormatException("Invalid move") };
            branches[value] = (write, direction, Field(rows[i + 3], "- Continue with state ", "."));
        }
        rules.Add(name, branches);
    }
    if (!rules.ContainsKey(state) || rules.Values.Any(pair => pair.Any(branch => !rules.ContainsKey(branch.Next)))) throw new FormatException("Undefined state");
    var tape = new HashSet<long>(); long position = 0;
    for (long i = 0; i < steps; i++)
    {
        var (write, direction, next) = rules[state][tape.Contains(position) ? 1 : 0];
        if (write) tape.Add(position); else tape.Remove(position); position = checked(position + direction); state = next;
    }
    return tape.Count;
}
const string test = "Begin in state A.\nPerform a diagnostic checksum after 2 steps.\nIn state A:\nIf the current value is 0:\n- Write the value 1.\n- Move one slot to the right.\n- Continue with state A.\nIf the current value is 1:\n- Write the value 0.\n- Move one slot to the left.\n- Continue with state A.";
if (Checksum(test) != 2) throw new Exception("Blueprint test");
Console.WriteLine($"C#: {Checksum(File.ReadAllText("../input.txt"))}");
