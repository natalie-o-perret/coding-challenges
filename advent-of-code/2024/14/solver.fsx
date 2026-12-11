open System
open System.Text.RegularExpressions

let solve (source: string) tree width height =
    let robots =
        source.TrimEnd('\r', '\n').Split('\n')
        |> Array.map (fun line ->
            let m = Regex.Match(line.TrimEnd('\r'), @"\Ap=(-?\d+),(-?\d+) v=(-?\d+),(-?\d+)\z")

            if not m.Success then
                invalidArg "source" "Invalid robot"

            [| for i in 1..4 -> Int64.Parse(m.Groups[i].Value) |])

    let modulo a b = ((a % b) + b) % b

    let positions t =
        robots
        |> Array.map (fun r ->
            modulo (modulo r[0] width + t * modulo r[2] width) width,
            modulo (modulo r[1] height + t * modulo r[3] height) height)

    if tree then
        // Maximise picture adjacency, penalising overlapping robots, over the complete period.
        let rec gcd a b = if b = 0L then a else gcd b (a % b)

        let score t =
            let occupied = positions t |> Set.ofArray

            let adjacent =
                occupied
                |> Seq.sumBy (fun (x, y) ->
                    (if Set.contains (x + 1L, y) occupied then 1 else 0)
                    + (if Set.contains (x, y + 1L) occupied then 1 else 0))

            adjacent - 4 * (robots.Length - occupied.Count), occupied.Count

        [ 1L .. width / (gcd width height) * height - 1L ]
        |> List.fold
            (fun (best, bestScore) t -> let s = score t in if s > bestScore then t, s else best, bestScore)
            (0L, score 0L)
        |> fst
    else
        let q = Array.zeroCreate<int64> 4

        for x, y in positions 100L do
            if x <> width / 2L && y <> height / 2L then
                let i = (if x > width / 2L then 1 else 0) + (if y > height / 2L then 2 else 0)
                q[i] <- q[i] + 1L

        Array.fold (*) 1L q

assert (solve "p=0,0 v=1,0\np=15,0 v=-1,0" true 101L 103L = 7L)
assert (solve "p=0,0 v=0,0" false 101L 103L = 0L)
