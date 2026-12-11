module Core

open System

let solve (source: string) part (threshold: int64) =
    let ps =
        source.Split('\n')
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let fields = line.Split(',')

            if fields.Length <> 2 then
                failwith "Invalid coordinate"

            let x, y = Int64.Parse(fields.[0].Trim()), Int64.Parse(fields.[1].Trim())

            if x < -1000000000L || x > 1000000000L || y < -1000000000L || y > 1000000000L then
                failwith "Coordinate out of bounds"

            x, y)

    if ps.Length = 0 || (Array.distinct ps).Length <> ps.Length then
        failwith "Expected distinct coordinates"

    let xs, ys = ps |> Array.map fst |> Array.sort, ps |> Array.map snd |> Array.sort
    let xmin, xmax, ymin, ymax = xs.[0], Array.last xs, ys.[0], Array.last ys

    if part = 1 then
        let areas = Array.zeroCreate<int64> ps.Length
        let infinite = Array.zeroCreate<bool> ps.Length

        for y in ymin..ymax do
            for x in xmin..xmax do
                let mutable best = Int64.MaxValue
                let mutable owner = -1

                for i in 0 .. ps.Length - 1 do
                    let px, py = ps.[i]
                    let d = abs (x - px) + abs (y - py)

                    if d < best then
                        best <- d
                        owner <- i
                    elif d = best then
                        owner <- -1

                if owner >= 0 then
                    areas.[owner] <- areas.[owner] + 1L

                    if x = xmin || x = xmax || y = ymin || y = ymax then
                        infinite.[owner] <- true

        areas |> Array.mapi (fun i a -> if infinite.[i] then 0L else a) |> Array.max
    else
        let minimum =
            ps
            |> Array.sumBy (fun (x, y) -> abs (x - xs.[ps.Length / 2]) + abs (y - ys.[ps.Length / 2]))

        if threshold <= minimum then
            0L
        else
            // Outside this margin, one axis alone reaches the threshold.
            let margin = (threshold - 1L) / int64 ps.Length

            let yc =
                [| for y in ymin - margin .. ymax + margin -> ys |> Array.sumBy (fun p -> abs (y - p)) |]
                |> Array.sort

            seq { xmin - margin .. xmax + margin }
            |> Seq.sumBy (fun x ->
                let limit = threshold - (xs |> Array.sumBy (fun p -> abs (x - p)))
                let mutable lo = 0
                let mutable hi = yc.Length

                while lo < hi do
                    let mid = lo + (hi - lo) / 2
                    if yc.[mid] < limit then lo <- mid + 1 else hi <- mid

                int64 lo)
