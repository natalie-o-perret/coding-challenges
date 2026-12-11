open System
open System.IO
open System.Text.RegularExpressions

let rec gcd a b = if b = 0L then a else gcd b (a % b)

let solve (text: string) extra =
    let discs =
        text.Trim().Split('\n')
        |> Array.mapi (fun index line ->
            let m =
                Regex.Match(line.Trim(), @"^Disc #(\d+) has (\d+) positions; at time=0, it is at position (\d+)\.$")

            if not m.Success then
                invalidArg "text" "Invalid disc"

            let i, size, pos =
                int m.Groups[1].Value, int64 m.Groups[2].Value, int64 m.Groups[3].Value

            if i <> index + 1 || size <= 0L || pos < 0L || pos >= size then
                invalidArg "text" "Invalid disc"

            size, pos)

    let discs = if extra then Array.append discs [| 11L, 0L |] else discs
    let mutable time = 0L
    let mutable step = 1L

    for i in 0 .. discs.Length - 1 do
        let size, pos = discs[i]
        let divisor = gcd step size

        if (time + int64 i + 1L + pos) % divisor <> 0L then
            invalidArg "text" "No solution"

        while (time + int64 i + 1L + pos) % size <> 0L do
            time <- Checked.(+) time step

        step <- Checked.(*) (step / divisor) size

    time

let sample =
    "Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1."

assert (solve sample false = 5L)
assert (solve sample true = 85L)

solve (File.ReadAllText "../input.txt") (Path.GetFileName(Environment.CurrentDirectory) = "02")
|> printfn "F#: %d"
