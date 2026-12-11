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
    let registers = Dictionary<string, int64>()
    let mutable highest = 0L

    for line in source.Trim().Split('\n') do
        let f = words line
        require (f.Length = 7 && f[3] = "if" && (f[1] = "inc" || f[1] = "dec"))
        registers.TryAdd(f[0], 0L) |> ignore
        registers.TryAdd(f[4], 0L) |> ignore
        let a, b, amount = registers[f[4]], int64 f[6], int64 f[2]

        let yes =
            match f[5] with
            | ">" -> a > b
            | "<" -> a < b
            | ">=" -> a >= b
            | "<=" -> a <= b
            | "==" -> a = b
            | "!=" -> a <> b
            | _ -> failwith "invalid comparison"

        if yes then
            registers[f[0]] <- registers[f[0]] + (if f[1] = "inc" then amount else -amount)
            highest <- max highest registers[f[0]]

    string (
        if part = 1 then
            (if registers.Count = 0 then 0L else Seq.max registers.Values)
        else
            highest
    )

assert (solve "a dec 1 if b == 0" 2 = "0")
assert (solve "a inc 5 if a == 0\na dec 10 if a == 5" 2 = "5")
assert (solve "b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10" 2 = "10")
printfn "F#: %s" (solve (File.ReadAllText "../input.txt") 2)
