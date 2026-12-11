open System.IO

let bestSquare serial maximum =
    if serial < 0L then
        invalidArg "serial" "Serial must be nonnegative"

    let sat = Array2D.zeroCreate<int> 301 301

    for y in 1..300 do
        for x in 1..300 do
            let rack = int64 (x + 10)

            let power =
                int (Checked.(*) (Checked.(+) (rack * int64 y) serial) rack / 100L % 10L) - 5

            sat[y, x] <- power + sat[y - 1, x] + sat[y, x - 1] - sat[y - 1, x - 1]

    let mutable best = System.Int32.MinValue
    let mutable answer = (0, 0, 0)

    for size in (if maximum = 3 then 3 else 1) .. maximum do
        for y in size..300 do
            for x in size..300 do
                let power =
                    sat[y, x] - sat[y - size, x] - sat[y, x - size] + sat[y - size, x - size]

                if power > best then
                    best <- power
                    answer <- (x - size + 1, y - size + 1, size)

    answer

let solve (source: string) =
    let x, y, size = bestSquare (int64 (source.Trim())) 300
    sprintf "%d,%d,%d" x y size

assert (bestSquare 18L 3 = (33, 45, 3))
assert (solve "18" = "90,269,16")
assert (solve "42" = "232,251,12")
File.ReadAllText("../input.txt") |> solve |> printfn "F#: %s"
