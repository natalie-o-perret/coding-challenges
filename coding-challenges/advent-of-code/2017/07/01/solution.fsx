open System
open System.IO
open System.Collections.Generic
open Checked

let require condition =
    if not condition then
        failwith "invalid input or failed assertion"

let words (s: string) =
    s.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)

let solve (source: string) part =
    let nodes = Dictionary<string, int64 * string array>()
    let parents = Dictionary<string, string>()

    for line in source.Trim().Split('\n') do
        let f = words (line.Replace("(", "").Replace(")", "").Replace(",", ""))
        require (f.Length >= 2 && (f.Length = 2 || f[2] = "->"))
        nodes.Add(f[0], (int64 f[1], if f.Length > 2 then f[3..] else [||]))

    for KeyValue(name, (_, children)) in nodes do
        for c in children do
            require (nodes.ContainsKey c)
            parents.Add(c, name)

    let roots = nodes.Keys |> Seq.filter (parents.ContainsKey >> not) |> Seq.toArray
    require (roots.Length = 1)
    let root = roots[0]
    let totals = Dictionary<string, int64>()
    let visiting = HashSet<string>()

    let rec total name =
        require (visiting.Add name)
        let weight, children = nodes[name]
        let sum = weight + Array.sumBy total children
        visiting.Remove name |> ignore
        totals.Add(name, sum)
        sum

    total root |> ignore
    require (totals.Count = nodes.Count)

    if part = 1 then
        root
    else
        let rec balanced name changed delta =
            let weight, children = nodes[name]
            let sub = children |> Array.map (fun c -> balanced c changed delta)

            if Array.exists Option.isNone sub || (Array.distinct sub |> Array.length) > 1 then
                None
            else
                Some(weight + (if name = changed then delta else 0L) + Array.sumBy Option.get sub)

        let answers = ResizeArray<int64>()

        for KeyValue(name, (weight, _)) in nodes do
            let mutable branch = name
            let mutable stop = false

            while not stop && parents.ContainsKey branch do
                let parent = parents[branch]

                match snd nodes[parent] |> Array.tryFind ((<>) branch) with
                | Some sibling ->
                    let delta = totals[sibling] - totals[branch]

                    if delta <> 0L && Option.isSome (balanced root name delta) then
                        answers.Add(weight + delta)

                    stop <- true
                | None -> branch <- parent

        require (answers.Count = 1)
        string answers[0]

assert (solve "root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)" 1 = "root")

assert
    (solve
        "pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)"
        1 = "tknk")

printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 1)
