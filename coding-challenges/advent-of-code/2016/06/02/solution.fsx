open System
open System.IO
open System.Text.RegularExpressions

let solve (s: string) part =

    let rows = s.Trim().Split('\n') |> Array.map (fun l -> l.TrimEnd('\r'))

    if
        rows[0].Length = 0
        || Array.exists
            (fun (r: string) -> r.Length <> rows[0].Length || Seq.exists (fun c -> c < 'a' || c > 'z') r)
            rows
    then
        failwith "invalid message"

    [| for j in 0 .. rows[0].Length - 1 ->
           rows
           |> Array.map (fun r -> r[j])
           |> Array.countBy id
           |> Array.sortBy (fun (c, n) -> (if part = 1 then -n else n), c)
           |> Array.head
           |> fst |]
    |> String

assert
    (solve
        "eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar"
        2 = [| "easter"; "advent" |][2 - 1])

printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
