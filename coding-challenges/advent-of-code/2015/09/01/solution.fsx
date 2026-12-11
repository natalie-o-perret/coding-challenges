open System
open System.IO

let shortestRoute (source: string) =
    let edges =
        source.Trim().Split('\n', StringSplitOptions.RemoveEmptyEntries)
        |> Array.fold
            (fun graph line ->
                match line.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries) with
                | [| start; "to"; finish; "="; text |] ->
                    match Int64.TryParse text with
                    | true, distance when distance >= 0L ->
                        graph |> Map.add (start, finish) distance |> Map.add (finish, start) distance
                    | _ -> invalidArg "source" "Invalid distance"
                | _ -> invalidArg "source" "Invalid route")
            Map.empty

    let cities =
        edges
        |> Map.keys
        |> Seq.collect (fun (a, b) -> [ a; b ])
        |> Set.ofSeq
        |> Set.toList

    let best values =
        if List.isEmpty values then None else Some(List.min values)

    let rec walk current remaining =
        match remaining with
        | [] -> Some 0L
        | _ ->
            remaining
            |> List.choose (fun next ->
                match Map.tryFind (current, next) edges with
                | None -> None
                | Some distance -> walk next (List.filter ((<>) next) remaining) |> Option.map ((+) distance))
            |> best

    match
        cities
        |> List.choose (fun start -> walk start (List.filter ((<>) start) cities))
        |> best
    with
    | Some distance -> distance
    | None -> invalidArg "source" "No full route"

assert (shortestRoute "London to Dublin = 464\nLondon to Belfast = 518\nDublin to Belfast = 141" = 605L)
assert (shortestRoute "A to B = 1\nA to C = 1\nB to C = 9" = 2L)
assert (shortestRoute "A to B = 0\nB to C = 5" = 5L)
assert (shortestRoute "A to B = 0" = 0L)

for invalid in [ ""; "A to B = 1\nC to D = 2"; "A to B = -1"; "A B 1" ] do
    let rejected =
        try
            shortestRoute invalid |> ignore
            false
        with :? ArgumentException ->
            true

    assert rejected

File.ReadAllText("../input.txt") |> shortestRoute |> printfn "F#: %d"
