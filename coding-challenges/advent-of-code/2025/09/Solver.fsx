module Solver

open System
open System.Text.RegularExpressions

let sample = "7,1\n11,1\n11,7\n9,7\n9,5\n2,5\n2,3\n7,3"
let notch = "0,0\n4,0\n4,4\n3,4\n3,1\n1,1\n1,4\n0,4"
let thin = "0,0\n3,0\n3,3\n2,3\n2,1\n1,1\n1,3\n0,3"

let neck =
    "0,0\n10,0\n10,10\n8,10\n8,6\n6,6\n6,4\n8,4\n8,2\n2,2\n2,4\n5,4\n5,10\n0,10"

let solve (source: string) filled =
    let points =
        source.Trim().Split('\n')
        |> Array.map (fun line ->
            let line = line.TrimEnd('\r')

            if not (Regex.IsMatch(line, "^[0-9]+,[0-9]+$")) then
                failwith "expected x,y"

            let values = line.Split(',') |> Array.map Int64.Parse

            if Array.exists (fun n -> n > 1000000000L) values then
                failwith "coordinate bound"

            values[0], values[1])

    let n = points.Length

    if n < 2 || n > 2000 || (Array.distinct points).Length <> n then
        failwith "red tile count or duplicates"

    let mutable valid = fun (_: int64 * int64) (_: int64 * int64) -> true

    if filled then
        if n < 4 then
            failwith "expected polygon"

        let edges = Array.init n (fun i -> points[i], points[(i + 1) % n])
        let bounds ((x, y), (xx, yy)) = min x xx, max x xx, min y yy, max y yy

        for i in 0 .. n - 1 do
            let ((x, y), (xx, yy)) = edges[i]

            if x <> xx && y <> yy then
                failwith "nonorthogonal edge"

            for j in 0 .. i - 1 do
                let l, r, t, b = bounds edges[i]
                let ll, rr, tt, bb = bounds edges[j]
                let left, right, top, bottom = max l ll, min r rr, max t tt, min b bb

                if left <= right && top <= bottom then
                    let adjacent = i = j + 1 || (j = 0 && i = n - 1)

                    if not adjacent || left <> right || top <> bottom then
                        failwith "self intersection"

        let axis values =
            let values = values |> Array.distinct |> Array.sort
            let result = ResizeArray<int64>()
            result.Add(values[0] - 1L)

            for v in values do
                if v > result[result.Count - 1] + 1L then
                    result.Add(result[result.Count - 1] + 1L)

                result.Add v

            result.Add(values[values.Length - 1] + 1L)
            result.ToArray()

        let xs, ys = axis (Array.map fst points), axis (Array.map snd points)
        let w, h = xs.Length, ys.Length

        if int64 w * int64 h > 4000000L then
            failwith "compressed grid bound"

        let xi = xs |> Array.mapi (fun i v -> v, i) |> dict
        let yi = ys |> Array.mapi (fun i v -> v, i) |> dict
        let grid = Array.zeroCreate<byte> (w * h)

        for ((x, y), (xx, yy)) in edges do
            for row in min yi[y] yi[yy] .. max yi[y] yi[yy] do
                for col in min xi[x] xi[xx] .. max xi[x] xi[xx] do
                    grid[row * w + col] <- 1uy

        // Continuous exterior necks can lie between adjacent integer columns.
        for row in 0 .. h - 1 do
            let crossings =
                edges
                |> Array.choose (fun ((x, top), (xx, bottom)) ->
                    if x = xx && min top bottom <= ys[row] && ys[row] < max top bottom then
                        Some xi[x]
                    else
                        None)
                |> Array.sort

            if crossings.Length % 2 <> 0 then
                failwith "odd scanline crossings"

            for i in 0..2 .. crossings.Length - 2 do
                for col in crossings[i] .. crossings[i + 1] do
                    grid[row * w + col] <- 1uy

        let prefix = Array2D.zeroCreate<int> (h + 1) (w + 1)

        for y in 0 .. h - 1 do
            for x in 0 .. w - 1 do
                prefix[y + 1, x + 1] <-
                    (if grid[y * w + x] = 0uy then 1 else 0) + prefix[y, x + 1] + prefix[y + 1, x]
                    - prefix[y, x]

        valid <-
            fun (x, y) (xx, yy) ->
                let l, r, t, b =
                    min xi[x] xi[xx], max xi[x] xi[xx], min yi[y] yi[yy], max yi[y] yi[yy]

                prefix[b + 1, r + 1] - prefix[t, r + 1] - prefix[b + 1, l] + prefix[t, l] = 0

    let mutable best = 0L

    for i in 0 .. n - 1 do
        let x, y = points[i]

        for j in 0 .. i - 1 do
            let xx, yy = points[j]
            let area = (abs (x - xx) + 1L) * (abs (y - yy) + 1L)

            if area > best && valid points[i] points[j] then
                best <- area

    best

let selfTest () =
    assert (solve sample false = 50L && solve sample true = 24L)
    assert (solve notch false = 25L && solve notch true = 10L)
    assert (solve thin true = 16L)
    assert (solve neck false = 121L && solve neck true = 42L)
    assert (solve "0,0\n1000000000,0\n1000000000,1000000000\n0,1000000000" true = 1000000002000000001L)
