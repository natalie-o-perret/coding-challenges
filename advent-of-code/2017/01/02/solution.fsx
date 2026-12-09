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
    let s = source.Trim()
    require (s.Length > 0 && (s |> Seq.forall (fun c -> c >= '0' && c <= '9')))
    require (part = 1 || s.Length % 2 = 0)
    let step = if part = 1 then 1 else s.Length / 2

    s
    |> Seq.mapi (fun i c ->
        if c = s[(i + step) % s.Length] then
            int64 (int c - int '0')
        else
            0L)
    |> Seq.sum
    |> string

assert (solve "1212" 2 = "6")
assert (solve "1111" 2 = "4")
assert (solve "1122" 2 = "0")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
