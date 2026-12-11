open System
open System.IO

let solve (source: string) part2 =
    let rows =
        source.Split('\n', StringSplitOptions.RemoveEmptyEntries)
        |> Array.map (fun l ->
            l.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
            |> Array.map bigint.Parse)

    if rows |> Array.exists (fun r -> r.Length <> 2) then
        failwith "Expected two columns"

    let a = rows |> Array.map (fun r -> r[0]) |> Array.sort
    let b = rows |> Array.map (fun r -> r[1]) |> Array.sort

    if part2 then
        let counts = b |> Array.countBy id |> Map.ofArray

        a
        |> Array.sumBy (fun n -> n * bigint (Map.tryFind n counts |> Option.defaultValue 0))
    else
        Array.map2 (fun x y -> abs (x - y)) a b |> Array.sum

assert (solve "1 3\n2 2\n3 3\n" false = 2I)
assert (solve "1 3\n2 2\n3 3\n" true = 8I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)
