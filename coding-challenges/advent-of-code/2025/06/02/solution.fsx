open System
open System.IO

let solve (source: string) =
    let raw = source.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')

    if raw.Length < 2 then
        failwith "empty worksheet"

    if
        raw[.. raw.Length - 2]
        |> Array.exists (Seq.exists (fun c -> c <> ' ' && (c < '0' || c > '9')))
    then
        failwith "invalid number"

    if raw[raw.Length - 1] |> Seq.exists (fun c -> c <> ' ' && c <> '+' && c <> '*') then
        failwith "invalid operator"

    let width = raw |> Array.map String.length |> Array.max
    let rows = raw |> Array.map (fun r -> r.PadRight width)
    let mutable total = 0I
    let mutable values = []
    let mutable ops = ""
    let mutable problems = 0

    for col in 0..width do
        if col = width || rows |> Array.forall (fun r -> r[col] = ' ') then
            if values <> [] || ops <> "" then
                if values = [] || ops.Length <> 1 then
                    failwith "expected one operator per problem"

                total <-
                    total
                    + (if ops = "+" then
                           List.sum values
                       else
                           List.fold (*) 1I values)

                values <- []
                ops <- ""
                problems <- problems + 1
        else
            let digits =
                rows[.. rows.Length - 2]
                |> Array.map (fun r -> string r[col])
                |> String.concat ""
                |> fun s -> s.Replace(" ", "")

            if digits <> "" then
                values <- bigint.Parse digits :: values

            let op = rows[rows.Length - 1][col]

            if op <> ' ' then
                ops <- ops + string op

    if problems = 0 then
        failwith "empty worksheet"

    total

assert (solve " 12   3\n  4  25\n +   * \n" = 95I)
assert (solve "1 0\n2 3\n+ *\n" = 15I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))
