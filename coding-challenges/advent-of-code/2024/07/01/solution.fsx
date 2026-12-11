open System
open System.IO

let rec possible target (ns: bigint list) concat =
    match ns with
    | [] -> failwith "Empty equation"
    | [ n ] -> target = n
    | n :: rest ->
        let scale = pown 10I (string n).Length

        (target >= n && possible (target - n) rest concat)
        || (n = 0I && target = 0I)
        || (n <> 0I && target % n = 0I && possible (target / n) rest concat)
        || (concat && target % scale = n && possible (target / scale) rest concat)

let solve (source: string) part2 =
    source.Split('\n', StringSplitOptions.RemoveEmptyEntries)
    |> Array.sumBy (fun line ->
        let fields = line.Split(':')

        if fields.Length <> 2 then
            failwith "Invalid equation"

        let target = bigint.Parse fields[0]

        let ns =
            fields[1].Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
            |> Array.map bigint.Parse
            |> Array.toList

        if target < 0I || ns.IsEmpty || List.exists ((>) 0I) ns then
            failwith "Invalid equation"

        if possible target (List.rev ns) part2 then target else 0I)

assert (solve "10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n" false = 30I)
assert (solve "10: 5 5\n15: 1 5\n20: 2 3 4\n123: 1 2 3\n7: 9 9\n" true = 168I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)
