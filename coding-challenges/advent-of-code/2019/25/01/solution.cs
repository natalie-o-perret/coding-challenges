#:project ../../intcode/Intcode.csproj
using System.Diagnostics;
using System.Text;
using System.Text.RegularExpressions;

static string? Password(string text) => Regex.Match(text, @"typing (\d+) on the keypad") is { Success: true } match ? match.Groups[1].Value : null;

static string[] Section(string text, string heading)
{
    var lines = text.Replace("\r", "").Split('\n');
    int start = Array.IndexOf(lines, heading);
    return start < 0 ? [] : lines.Skip(start + 1).TakeWhile(s => s.StartsWith("- ")).Select(s => s[2..]).ToArray();
}

static (string Name, string[] Doors, string[] Items) Room(string text)
{
    var names = Regex.Matches(text, @"^== (.+) ==$", RegexOptions.Multiline);
    if (names.Count == 0) throw new InvalidOperationException("Missing room description");
    var last = names[^1];
    var tail = text[last.Index..];
    return (last.Groups[1].Value, Section(tail, "Doors here lead:"), Section(tail, "Items here:"));
}

static (string Text, VmState State) Exchange(IntcodeVm vm, string? command = null)
{
    if (command is not null) foreach (char c in command + "\n") vm.Inputs.Enqueue(c);
    var text = new StringBuilder();
    // shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
    while (text.Length < 100_000)
    {
        var result = vm.RunLimited(1_000_000);
        if (result.State != VmState.Output) return (text.ToString(), result.State);
        if (result.Value < 0 || result.Value >= 128) throw new InvalidOperationException("Non-ASCII adventure output");
        text.Append((char)result.Value);
    }
    return (text.ToString(), VmState.Running);
}

static bool SafeItem(IntcodeVm snapshot, string item)
{
    var trial = snapshot.Copy();
    if (Exchange(trial, "take " + item).State != VmState.Blocked) return false;
    var inventory = Exchange(trial, "inv");
    if (inventory.State != VmState.Blocked || !Section(inventory.Text, "Items in your inventory:").Contains(item)) return false;
    if (Exchange(trial, "drop " + item).State != VmState.Blocked) return false;
    inventory = Exchange(trial, "inv");
    return inventory.State == VmState.Blocked && !Section(inventory.Text, "Items in your inventory:").Contains(item);
}

static string[] Route(Dictionary<string, Dictionary<string, string>> graph, string start, string target)
{
    var queue = new Queue<(string, string[])>();
    queue.Enqueue((start, []));
    var seen = new HashSet<string> { start };
    while (queue.TryDequeue(out var entry))
    {
        var (current, route) = entry;
        if (current == target) return route;
        foreach (var (direction, neighbour) in graph[current])
            if (seen.Add(neighbour)) queue.Enqueue((neighbour, [.. route, direction]));
    }
    throw new InvalidOperationException("Disconnected adventure map");
}

static string Solve(string source)
{
    var initial = new IntcodeVm(IntcodeVm.Parse(source));
    var opening = Exchange(initial);
    if (Password(opening.Text) is string direct) return direct;
    if (opening.State != VmState.Blocked) throw new InvalidOperationException("Adventure did not request a command");
    string first = Room(opening.Text).Name;
    var snapshots = new Dictionary<string, IntcodeVm> { [first] = initial.Copy() };
    var descriptions = new Dictionary<string, string> { [first] = opening.Text };
    var graph = new Dictionary<string, Dictionary<string, string>> { [first] = new() };
    var queue = new Queue<string>(); queue.Enqueue(first);
    var items = new List<(string Room, string Item)>();
    (string Room, string Direction)? checkpoint = null;
    while (queue.TryDequeue(out var current))
    {
        var room = Room(descriptions[current]);
        foreach (string item in room.Items) if (SafeItem(snapshots[current], item)) items.Add((current, item));
        foreach (string direction in room.Doors)
        {
            if (direction is not ("north" or "south" or "east" or "west")) throw new InvalidOperationException("Unknown adventure direction");
            var trial = snapshots[current].Copy();
            var reply = Exchange(trial, direction);
            if (Password(reply.Text) is string code) return code;
            if (reply.State != VmState.Blocked) throw new InvalidOperationException("Movement did not return to a prompt");
            if (reply.Text.Contains("Alert!")) { checkpoint = (current, direction); continue; }
            string destination = Room(reply.Text).Name;
            graph[current][direction] = destination;
            if (!snapshots.ContainsKey(destination))
            {
                snapshots[destination] = trial; descriptions[destination] = reply.Text;
                graph[destination] = new(); queue.Enqueue(destination);
            }
        }
    }
    if (checkpoint is null) throw new InvalidOperationException("Pressure floor not found");
    var vm = initial.Copy();
    string location = first;
    void Travel(string target)
    {
        foreach (string direction in Route(graph, location, target))
        {
            var reply = Exchange(vm, direction);
            if (reply.State != VmState.Blocked) throw new InvalidOperationException("Failed to follow explored route");
            location = Room(reply.Text).Name;
        }
        if (location != target) throw new InvalidOperationException("Route reached the wrong room");
    }
    foreach (var (room, item) in items)
    {
        Travel(room);
        if (Exchange(vm, "take " + item).State != VmState.Blocked) throw new InvalidOperationException("Could not collect safe item");
    }
    Travel(checkpoint.Value.Room);
    var inventory = Exchange(vm, "inv");
    string[] held = Section(inventory.Text, "Items in your inventory:");
    if (inventory.State != VmState.Blocked || !held.ToHashSet().SetEquals(items.Select(i => i.Item))) throw new InvalidOperationException("Inventory mismatch");
    for (System.Numerics.BigInteger mask = 0; mask < (System.Numerics.BigInteger.One << held.Length); mask++)
    {
        var trial = vm.Copy();
        for (int i = 0; i < held.Length; i++)
            if ((mask & (System.Numerics.BigInteger.One << i)) == 0 && Exchange(trial, "drop " + held[i]).State != VmState.Blocked)
                throw new InvalidOperationException("Could not prepare inventory subset");
        if (Password(Exchange(trial, checkpoint.Value.Direction).Text) is string code) return code;
    }
    throw new InvalidOperationException("No inventory subset passed the pressure floor");
}

IntcodeVm.SelfTest();
Debug.Assert(Password("typing 98765 on the keypad") == "98765" && Password("Room 42") is null);
Debug.Assert(Room("== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n").Name == "Dock");
Debug.Assert(Exchange(new IntcodeVm([1105, 1, 0])).State == VmState.Running);
Console.WriteLine("C#: " + Solve(File.ReadAllText("../input.txt")));
