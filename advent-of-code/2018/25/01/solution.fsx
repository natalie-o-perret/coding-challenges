open System
open System.IO

let solve (source: string) =
    let points =
        source.Split('\n')
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let p = line.Split(',') |> Array.map (fun s -> bigint.Parse(s.Trim()))

            if p.Length <> 4 then
                failwith "Expected four coordinates"

            p)

    let parent = Array.init points.Length id

    let rec root i =
        if parent.[i] = i then
            i
        else
            parent.[i] <- root parent.[i]
            parent.[i]

    for i in 0 .. points.Length - 1 do
        for j in 0 .. i - 1 do
            if (Array.map2 (fun a b -> abs (a - b)) points.[i] points.[j] |> Array.sum) <= 3I then
                parent.[root i] <- root j

    [| 0 .. points.Length - 1 |]
    |> Array.filter (fun i -> root i = i)
    |> Array.length

assert (solve "0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0" = 2)
assert (solve "" = 0)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))
