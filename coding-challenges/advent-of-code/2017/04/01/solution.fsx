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
    source.Trim().Split('\n')
    |> Array.filter (fun line ->
        let ws =
            words line
            |> Array.map (fun w ->
                if part = 1 then
                    w
                else
                    w.ToCharArray() |> Array.sort |> System.String)

        Set.count (Set.ofArray ws) = ws.Length)
    |> Array.length
    |> string

assert (solve "abc bca\nfoo bar\nx x\nabc cab bca" 1 = "3")
assert (solve "aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca" 1 = "3")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 1)
