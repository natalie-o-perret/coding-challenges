open System
open System.IO

let solve count (source: string) =
    let points =
        source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
        |> Array.map (fun line ->
            let fields = line.Split(',')

            if fields.Length <> 3 then
                failwith "expected three coordinates"

            fields
            |> Array.map (fun s ->
                let digits = if s.StartsWith "-" then s[1..] else s

                if digits = "" || digits |> Seq.exists (fun c -> c < '0' || c > '9') then
                    failwith "invalid coordinate"

                let x = int64 s

                if x < -1000000000L || x > 1000000000L then
                    failwith "coordinate exceeds 10^9"

                x))

    let n = points.Length
    // shortcut: quadratic edge storage, replace all-pairs sorting above 3000 boxes
    if n < 2 || n > 3000 then
        failwith "expected 2..3000 boxes"

    let edges =
        [| for i in 0 .. n - 1 do
               for j in i + 1 .. n - 1 do
                   let distance =
                       Array.map2 (fun (a: int64) (b: int64) -> pown (bigint a - bigint b) 2) points[i] points[j]
                       |> Array.sum

                   yield distance, i, j |]
        |> Array.sort

    if count < 0 || count > edges.Length then
        failwith "not enough pairs"

    let parent, sizes = Array.init n id, Array.create n 1

    let rec root i =
        if parent[i] = i then
            i
        else
            parent[i] <- root parent[i]
            parent[i]

    for _, i, j in edges |> Array.take count do
        let a, b = root i, root j

        if a <> b then
            let a, b = if sizes[a] < sizes[b] then b, a else a, b
            parent[b] <- a
            sizes[a] <- sizes[a] + sizes[b]

    [| for i in 0 .. n - 1 do
           if parent[i] = i then
               yield sizes[i] |]
    |> Array.sortDescending
    |> Array.truncate 3
    |> Array.fold (fun acc x -> acc * bigint x) 1I

assert (solve 3 "1,0,0\n2,0,0\n4,0,0\n8,0,0\n" = 3I)
assert (solve 2 "1,0,0\n3,0,0\n5,0,0\n7,0,0\n" = 3I)
assert (solve 2 "1,0,0\n4,100,100\n8,0,0\n12,100,100\n" = 4I)
assert (solve 3 "-999999998,0,0\n1,0,0\n1000000000,0,0\n1,1,0\n" = 4I)
printfn "F#: %O" (solve 1000 (File.ReadAllText "../input.txt"))
