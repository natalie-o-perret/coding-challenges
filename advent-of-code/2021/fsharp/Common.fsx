open System
open System.Numerics
open System.Text.RegularExpressions
open Microsoft.FSharp.Core.Operators.Checked

let require condition message =
    if not condition then
        invalidArg "input" message

let lines (input: string) =
    input.Replace("\r", "").Split('\n', StringSplitOptions.RemoveEmptyEntries ||| StringSplitOptions.TrimEntries)

let blocks (input: string) =
    Regex.Split(input.Trim().Replace("\r", ""), @"\n\s*\n")

let numbers (input: string) =
    Regex.Matches(input, @"-?\d+")
    |> Seq.map (fun m -> int64 m.Value)
    |> Seq.toArray

let grid minimum input =
    let rows = lines input
    require (rows.Length > 0 && rows[0].Length > 0) "Empty grid"

    require
        (rows
         |> Array.forall (fun r ->
             r.Length = rows[0].Length
             && r |> Seq.forall (fun c -> c >= char (int '0' + minimum) && c <= '9')))
        "Invalid grid"

    rows
    |> Array.map (fun row -> row |> Seq.map (fun c -> int c - int '0') |> Seq.toArray)

let neighbours x y width height =
    [| if x > 0 then
           x - 1, y
       if x + 1 < width then
           x + 1, y
       if y > 0 then
           x, y - 1
       if y + 1 < height then
           x, y + 1 |]

let rejects action =
    try
        action () |> ignore
        false
    with :? ArgumentException ->
        true
