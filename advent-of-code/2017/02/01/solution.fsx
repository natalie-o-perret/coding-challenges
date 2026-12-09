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
    |> Array.sumBy (fun line ->
        let row = words line |> Array.map int64
        require (row.Length > 0 && Array.forall (fun n -> n > 0L) row)

        if part = 1 then
            Array.max row - Array.min row
        else
            let pairs =
                [| for i in 0 .. row.Length - 1 do
                       for j in i + 1 .. row.Length - 1 do
                           let a, b = max row[i] row[j], min row[i] row[j]

                           if a % b = 0L then
                               yield a / b |]

            require (pairs.Length = 1)
            pairs[0])
    |> string

assert (solve "2 4\n3 9" 1 = "8")
assert (solve "5 9 2 8\n9 4 7 3\n3 8 6 5" 1 = "18")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 1)
