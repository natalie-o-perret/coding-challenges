open System
open System.IO
open System.Text.RegularExpressions

let highScore players last =
    if players <= 0 || last < 0 then
        invalidArg "source" "Invalid game"

    let before = Array.zeroCreate (Checked.(+) last 1)
    let after = Array.zeroCreate (last + 1)
    let scores = Array.zeroCreate<int64> players
    let mutable current = 0

    for marble in 1..last do
        if marble % 23 <> 0 then
            let left = after[current]
            let right = after[left]
            before[marble] <- left
            after[marble] <- right
            after[left] <- marble
            before[right] <- marble
            current <- marble
        else
            for _ in 1..7 do
                current <- before[current]

            let player = (marble - 1) % players
            scores[player] <- Checked.(+) scores[player] (int64 marble + int64 current)
            after[before[current]] <- after[current]
            before[after[current]] <- before[current]
            current <- after[current]

    Array.max scores

let solve (source: string) =
    let m =
        Regex.Match(source.Trim(), @"\A(\d+) players; last marble is worth (\d+) points\z")

    if not m.Success then
        invalidArg "source" "Invalid marble game"

    highScore (int m.Groups[1].Value) (Checked.(*) (int m.Groups[2].Value) 100)

assert (highScore 9 25 = 32L)
assert (highScore 10 1618 = 8317L)
assert (highScore 13 7999 = 146373L)
assert (solve "9 players; last marble is worth 25 points" = 22563L)
File.ReadAllText("../input.txt") |> solve |> printfn "F#: %d"
