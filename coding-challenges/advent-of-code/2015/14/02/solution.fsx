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

let racePoints racers seconds =
    if
        seconds < 0L
        || Array.isEmpty racers
        || Array.exists (fun (s, f, r) -> s < 0L || f <= 0L || r < 0L) racers
    then
        invalidArg "race" "Invalid race"

    let points = Array.zeroCreate<int64> racers.Length

    for second in 1L .. seconds do
        let distances = racers |> Array.map (fun racer -> distance racer second)
        let lead = Array.max distances

        for i in 0 .. racers.Length - 1 do
            if distances.[i] = lead then
                points.[i] <- points.[i] + 1L

    points

let sample =
    parse
        "Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.\nDancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."

assert (racePoints sample 1000L = [| 312L; 689L |])
assert (racePoints sample 2503L = [| 945L; 1564L |])
assert (racePoints sample 0L = [| 0L; 0L |])
assert (racePoints [| 2L, 1L, 1L; 2L, 1L, 1L |] 5L = [| 5L; 5L |])

for racers, seconds in [ [||], 1L; sample, -1L; [| 1L, 0L, 1L |], 1L ] do
    let rejected =
        try
            racePoints racers seconds |> ignore
            false
        with :? System.ArgumentException ->
            true

    assert rejected

File.ReadAllText("../input.txt")
|> parse
|> fun racers -> racePoints racers 2503L |> Array.max |> printfn "F#: %d"
