open System
open System.IO
open System.Collections.Generic
open System.Text.RegularExpressions

let solve (text: string) target =
    let rules = Dictionary<int, (string * int) * (string * int)>()
    let bots = Dictionary<int, ResizeArray<int64>>()
    let outputs = Dictionary<int, int64>()
    let initial = ResizeArray<int * int64>()
    let ready = Queue<int>()

    let give kind id value =
        if kind = "output" then
            outputs.Add(id, value)
        else
            if not (bots.ContainsKey id) then
                bots[id] <- ResizeArray()

            bots[id].Add value

            if bots[id].Count = 2 then
                ready.Enqueue id

    for line in text.Trim().Split('\n') do
        let m = Regex.Match(line.Trim(), @"^value (\d+) goes to bot (\d+)$")

        if m.Success then
            initial.Add(int m.Groups[2].Value, int64 m.Groups[1].Value)
        else
            let m =
                Regex.Match(line.Trim(), @"^bot (\d+) gives low to (bot|output) (\d+) and high to (bot|output) (\d+)$")

            if not m.Success then
                invalidArg "text" "Invalid bot instruction"

            rules.Add(
                int m.Groups[1].Value,
                ((m.Groups[2].Value, int m.Groups[3].Value), (m.Groups[4].Value, int m.Groups[5].Value))
            )

    for id, value in initial do
        give "bot" id value

    let mutable compare = -1

    while ready.Count > 0 do
        let id = ready.Dequeue()

        if bots[id].Count <> 2 then
            invalidArg "text" "Bot capacity exceeded"

        let low, high = Seq.min bots[id], Seq.max bots[id]
        bots[id].Clear()

        if (low, high) = target then
            compare <- id

        let (lk, li), (hk, hi) = rules[id]
        give lk li low
        give hk hi high

    compare, outputs

let sample =
    "value 5 goes to bot 2\nbot 2 gives low to bot 1 and high to bot 0\nvalue 3 goes to bot 1\nbot 1 gives low to output 1 and high to bot 0\nbot 0 gives low to output 2 and high to output 0\nvalue 2 goes to bot 2"

let c, o = solve sample (2L, 5L)
assert (c = 2 && o[0] * o[1] * o[2] = 30L)
let compare, outputs = solve (File.ReadAllText "../input.txt") (17L, 61L)
let part2 = Path.GetFileName(Environment.CurrentDirectory) = "02"

if not part2 && compare < 0 then
    invalidArg "text" "No matching comparison"

printfn
    "F#: %d"
    (if part2 then
         Checked.(*) (Checked.(*) outputs[0] outputs[1]) outputs[2]
     else
         int64 compare)
