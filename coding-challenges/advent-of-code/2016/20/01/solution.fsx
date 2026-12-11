open System.IO

let solve (source: string) maximum =
    let ranges =
        source.Split('\n')
        |> Array.map _.Trim()
        |> Array.filter ((<>) "")
        |> Array.map (fun line ->
            let t = line.Split('-')

            if t.Length <> 2 then
                failwith "Invalid range"

            let a, b = int64 t[0], int64 t[1]

            if a < 0L || a > b || b > maximum then
                failwith "Invalid bounds"

            a, b)

    let mutable cursor = 0L
    let mutable count = 0L
    let mutable first = None

    for a, b in Array.append ranges [| maximum + 1L, maximum + 1L |] |> Array.sort do
        if a > cursor then
            if first.IsNone then
                first <- Some cursor

            count <- count + a - cursor

        cursor <- max cursor (b + 1L)

    first, count

assert (solve "5-8\n0-2\n4-7" 9L = (Some 3L, 2L))
assert (solve "0-4294967295" 4294967295L = (None, 0L))

printfn
    "F#: %d"
    (solve (File.ReadAllText "../input.txt") 4294967295L
     |> fst
     |> Option.defaultWith (fun () -> failwith "No allowed address"))
