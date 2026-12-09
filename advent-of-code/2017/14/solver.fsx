#load "../common/Knot.fsx"
open System.Collections.Generic

let regionCount (cells: seq<int>) =
    let remaining = HashSet cells
    let mutable groups = 0

    while remaining.Count > 0 do
        let pending = Stack<int>()
        let first = Seq.head remaining
        remaining.Remove first |> ignore
        pending.Push first
        groups <- groups + 1

        while pending.Count > 0 do
            let n = pending.Pop()

            let neighbours =
                [ n - 128; n + 128 ]
                @ (if n % 128 > 0 then [ n - 1 ] else [])
                @ (if n % 128 < 127 then [ n + 1 ] else [])

            for other in neighbours do
                if remaining.Remove other then
                    pending.Push other

    groups

let solve (source: string) part =
    let key = source.TrimEnd('\r', '\n')

    if key.Length = 0 || key.Contains('\r') || key.Contains('\n') then
        failwith "invalid key"

    let cells =
        [| for y in 0..127 do
               let bytes = Knot.hash (sprintf "%s-%d" key y)

               for i in 0..15 do
                   for bit in 0..7 do
                       if int bytes[i] &&& (128 >>> bit) <> 0 then
                           yield y * 128 + i * 8 + bit |]

    if part = 1 then cells.Length else regionCount cells
