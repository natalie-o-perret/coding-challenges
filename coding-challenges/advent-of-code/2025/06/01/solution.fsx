open System
open System.IO

let solve (source: string) =
    let rows = source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')

    if rows.Length < 2 then
        failwith "empty worksheet"

    let data = rows[.. rows.Length - 2]

    if data |> Array.exists (Seq.exists (fun c -> c <> ' ' && (c < '0' || c > '9'))) then
        failwith "invalid number"

    let operators = rows[rows.Length - 1]

    if operators |> Seq.exists (fun c -> c <> ' ' && c <> '+' && c <> '*') then
        failwith "invalid operator"

    let ops = operators.Split(' ', StringSplitOptions.RemoveEmptyEntries)

    let numbers =
        data
        |> Array.map (fun row -> row.Split(' ', StringSplitOptions.RemoveEmptyEntries) |> Array.map bigint.Parse)

    if
        ops.Length = 0
        || ops |> Array.exists (fun op -> op <> "+" && op <> "*")
        || numbers |> Array.exists (fun r -> r.Length <> ops.Length)
    then
        failwith "ragged worksheet"

    ops
    |> Array.mapi (fun col op ->
        let values = numbers |> Array.map (fun row -> row[col])

        if op = "+" then
            Array.sum values
        else
            Array.fold (*) 1I values)
    |> Array.sum

assert (solve " 12   3\n  4  25\n +   * \n" = 91I)
assert (solve "1 0\n2 3\n+ *\n" = 3I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))
