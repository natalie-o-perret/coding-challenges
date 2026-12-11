open System
open System.IO
open System.Collections.Generic
open Checked

let require condition =
    if not condition then
        failwith "invalid input or failed assertion"

let words (s: string) =
    s.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)

let solve (source: string) part =
    let jumps = words source |> Array.map int64
    let mutable position = 0L
    let mutable steps = 0L

    while position >= 0L && position < int64 jumps.Length do
        let i = int position
        let offset = jumps[i]
        jumps[i] <- offset + (if part = 2 && offset >= 3L then -1L else 1L)
        position <- position + offset
        steps <- steps + 1L

    string steps

assert (solve "-1" 2 = "1")
assert (solve "0\n3\n0\n1\n-3" 2 = "10")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
