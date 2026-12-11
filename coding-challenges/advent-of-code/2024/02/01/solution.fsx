open System
open System.IO

let safe row =
    [ -1I; 1I ]
    |> List.exists (fun sign ->
        row
        |> Array.pairwise
        |> Array.forall (fun (a, b) -> let d = (b - a) * sign in d >= 1I && d <= 3I))

let solve (source: string) part2 =
    source.Split('\n', StringSplitOptions.RemoveEmptyEntries)
    |> Array.map (fun l ->
        l.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
        |> Array.map bigint.Parse)
    |> Array.filter (fun r ->
        safe r
        || (part2
            && ([ 0 .. r.Length - 1 ]
                |> List.exists (fun i ->
                    r
                    |> Array.indexed
                    |> Array.choose (fun (j, n) -> if i = j then None else Some n)
                    |> safe))))
    |> Array.length
    |> bigint

assert (solve "1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n" false = 2I)
assert (solve "1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n" true = 5I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)
