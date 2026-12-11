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

    sections[1].Split('\n')
    |> Array.map number
    |> Array.filter (fun id -> ranges |> Array.exists (fun (low, high) -> low <= id && id <= high))
    |> Array.length

assert (solve "2-4\n4-6\n9-9\n\n1\n2\n6\n9\n" = 3)
assert (solve "0-0\n\n0\n0\n1\n" = 2)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))
