open System.IO
open System.Text.RegularExpressions
open System.Collections.Generic

let solve (source: string) =
    let ids = HashSet<bigint>()

    let claims =
        source.Split '\n'
        |> Array.filter (fun line -> line.Trim() <> "")
        |> Array.map (fun line ->
            let m =
                Regex.Match(line, @"^\s*#([0-9]+) @ ([0-9]+),([0-9]+): ([0-9]+)x([0-9]+)\s*$")

            if not m.Success then
                failwith "invalid claim"

            let v = [| for i in 1..5 -> bigint.Parse m.Groups[i].Value |]

            if v[3] = 0I || v[4] = 0I || not (ids.Add v[0]) then
                failwith "empty or duplicate claim"

            v[1], v[2], v[1] + v[3], v[2] + v[4])

    let xs =
        claims
        |> Array.collect (fun (x, _, r, _) -> [| x; r |])
        |> Array.distinct
        |> Array.sort

    let ys =
        claims
        |> Array.collect (fun (_, y, _, b) -> [| y; b |])
        |> Array.distinct
        |> Array.sort

    let xi = xs |> Array.mapi (fun i x -> x, i) |> dict
    let yi = ys |> Array.mapi (fun i y -> y, i) |> dict
    let grid = Array2D.zeroCreate<int> xs.Length ys.Length

    for x, y, r, b in claims do
        let a, c, d, e = xi[x], yi[y], xi[r], yi[b]
        grid[a, c] <- grid[a, c] + 1
        grid[d, c] <- grid[d, c] - 1
        grid[a, e] <- grid[a, e] - 1
        grid[d, e] <- grid[d, e] + 1

    let mutable area = 0I

    for x in 0 .. xs.Length - 1 do
        for y in 0 .. ys.Length - 1 do
            grid[x, y] <-
                grid[x, y]
                + (if x > 0 then grid[x - 1, y] else 0)
                + (if y > 0 then grid[x, y - 1] else 0)
                - (if x > 0 && y > 0 then grid[x - 1, y - 1] else 0)

            if x + 1 < xs.Length && y + 1 < ys.Length && grid[x, y] > 1 then
                area <- area + (xs[x + 1] - xs[x]) * (ys[y + 1] - ys[y])

    area

assert (solve "#1 @ 1,3: 4x4\n#2 @ 3,1: 4x4\n#3 @ 5,5: 2x2" = 4I)
assert (solve "#1 @ 0,0: 2x2\n#2 @ 2,0: 2x2" = 0I)
assert (solve "#1 @ 0,0: 1000000000x2\n#2 @ 0,0: 1000000000x2" = 2000000000I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt"))
