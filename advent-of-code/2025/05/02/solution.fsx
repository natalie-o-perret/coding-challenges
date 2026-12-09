open System
open System.IO

let number (s: string) =
    if s = "" || s |> Seq.exists (fun c -> c < '0' || c > '9') then
        failwith "invalid ID"

    bigint.Parse s

let solve (source: string) =
    let sections = source.Replace("\r\n", "\n").Trim().Split("\n\n")

    if sections.Length <> 2 then
        failwith "expected ranges and IDs"

    sections[1].Split('\n') |> Array.iter (number >> ignore)

    let ranges =
        sections[0].Split('\n')
        |> Array.map (fun line ->
            let parts = line.Split('-')

            if parts.Length <> 2 then
                failwith "invalid range"

            let low, high = number parts[0], number parts[1]

            if low > high then
                failwith "reversed range"

            low, high)
        |> Array.sort

    ranges
    |> Array.fold
        (fun (total, last) (low, high) -> total + max 0I (high - max low (last + 1I) + 1I), max last high)
        (0I, -1I)
    |> fst

assert (solve "2-4\n4-6\n9-9\n\n1\n2\n6\n9\n" = 6I)
assert (solve "0-0\n1-1\n0-1\n\n9\n" = 2I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))
