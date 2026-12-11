open System
open System.IO
open System.Text.RegularExpressions

let password (source: string) clicks =
    let text = source.TrimEnd('\r', '\n')
    let lines = if text = "" then [||] else text.Split('\n')
    let mutable position = 50L
    let mutable total = 0L

    for raw in lines do
        let line = raw.TrimEnd('\r')

        if not (Regex.IsMatch(line, "^[LR][0-9]+$")) then
            failwith "Expected L/R and a nonnegative distance"

        let distance = Int64.Parse(line.Substring(1))
        let remainder = distance % 100L

        let extra =
            if line[0] = 'R' then
                position + remainder >= 100L
            else
                position > 0L && remainder >= position

        let crossings = distance / 100L + (if extra then 1L else 0L)
        position <- (position + (if line[0] = 'R' then remainder else -remainder) + 100L) % 100L

        total <-
            Checked.(+)
                total
                (if clicks then crossings
                 elif position = 0L then 1L
                 else 0L)

    total

let example = "L50\nL100\nR200\nL0\nR1\nL101\nR1000"
assert (password example false = 6L)
assert (password example true = 16L)
assert (password "L50\nL0\nR0\nL1\nR1" true = 2L)
assert (password "R1050" true = 11L)
assert (password "L1050" true = 11L)
assert (password "" true = 0L)
printfn "F#: %d" (password (File.ReadAllText "../input.txt") false)
