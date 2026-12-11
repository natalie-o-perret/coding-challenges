open System.IO
open System.Text.RegularExpressions

let parse (source: string) =
    source.Split('\n')
    |> Array.filter (System.String.IsNullOrWhiteSpace >> not)
    |> Array.map (fun line ->
        let m =
            Regex.Match(
                line.Trim(),
                @"^\S+ can fly (\d+) km/s for (\d+) seconds, but then must rest for (\d+) seconds\.$"
            )

        if not m.Success then
            failwith "Invalid reindeer"

        int64 m.Groups.[1].Value, int64 m.Groups.[2].Value, int64 m.Groups.[3].Value)

let distance (speed, flying, resting) seconds =
    speed
    * (seconds / (flying + resting) * flying
       + min flying (seconds % (flying + resting)))

let winningDistance racers seconds =
    if
        seconds < 0L
        || Array.isEmpty racers
        || Array.exists (fun (s, f, r) -> s < 0L || f <= 0L || r < 0L) racers
    then
        invalidArg "race" "Invalid race"

    racers |> Array.map (fun racer -> distance racer seconds) |> Array.max

let sample =
    parse
        "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."

assert (winningDistance sample 1000L = 1120L)
assert (winningDistance sample 2503L = 2660L)
assert (winningDistance sample 0L = 0L)
assert (distance sample.[0] 10L = 140L && distance sample.[0] 137L = 140L)
assert (winningDistance [| 2L, 1L, 0L |] 3L = 6L)

for racers, seconds in [ [||], 1L; sample, -1L; [| 1L, 0L, 1L |], 1L ] do
    let rejected =
        try
            winningDistance racers seconds |> ignore
            false
        with :? System.ArgumentException ->
            true

    assert rejected

File.ReadAllText("../input.txt")
|> parse
|> fun racers -> winningDistance racers 2503L |> printfn "F#: %d"
