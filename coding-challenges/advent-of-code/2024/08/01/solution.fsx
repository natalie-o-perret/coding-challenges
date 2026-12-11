open System
open System.IO

let solve (source: string) part2 =
    let grid = source.Replace("\r", "").TrimEnd('\n').Split('\n')
    let h, w = grid.Length, grid[0].Length

    if w = 0 || (grid |> Array.exists (fun r -> r.Length <> w)) then
        failwith "Ragged grid"

    let points =
        [ for y in 0 .. h - 1 do
              for x in 0 .. w - 1 do
                  if grid[y][x] <> '.' then
                      yield grid[y][x], (x, y) ]
        |> List.groupBy fst

    let found = Collections.Generic.HashSet<int * int>()

    for _, group in points do
        for _, (ax, ay) in group do
            for _, (bx, by) in group do
                if (ax, ay) <> (bx, by) then
                    let rec gcd a b = if b = 0 then a else gcd b (a % b)
                    let divisor = if part2 then gcd (abs (bx - ax)) (abs (by - ay)) else 1
                    let dx, dy = (bx - ax) / divisor, (by - ay) / divisor
                    let mutable x = if part2 then ax else ax - dx
                    let mutable y = if part2 then ay else ay - dy
                    let mutable running = true

                    while running && x >= 0 && x < w && y >= 0 && y < h do
                        found.Add(x, y) |> ignore

                        if not part2 then
                            running <- false

                        x <- x - dx
                        y <- y - dy

    bigint found.Count

assert (solve "A....\n.....\n..A..\n.....\n....A\n" false = 2I)
assert (solve "A....\n.....\n..A..\n.....\n....A\n" true = 5I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)
