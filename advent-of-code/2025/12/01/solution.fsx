open System
open System.IO
open System.Collections.Generic
open System.Text.RegularExpressions

let orientations (cells: (int * int) array) =
    [| for flip in [ 1; -1 ] do
           let mutable shape = cells |> Array.map (fun (x, y) -> x, y * flip)

           for _ in 1..4 do
               let left = shape |> Array.map fst |> Array.min
               let top = shape |> Array.map snd |> Array.min
               yield shape |> Array.map (fun (x, y) -> x - left, y - top) |> Array.sort
               shape <- shape |> Array.map (fun (x, y) -> -y, x) |]
    |> Array.distinct

let fits (shapes: (int * int) array array) width height (originalCounts: int array) =
    if
        width <= 0
        || height <= 0
        || originalCounts.Length <> shapes.Length
        || Array.exists ((>) 0) originalCounts
    then
        failwith "invalid region"

    // Keep the search frontier on the shorter side.
    let width, height = min width height, max width height
    let size = Checked.(*) width height

    let area =
        Array.map2 (fun shape count -> int64 (Array.length shape) * int64 count) shapes originalCounts
        |> Array.sum

    let side =
        shapes |> Array.collect id |> Array.map (fun (x, y) -> max x y + 1) |> Array.max

    let pieces = originalCounts |> Array.sum

    if area > int64 size then
        false
    elif pieces <= Checked.(*) (width / side) (height / side) then
        true
    else
        let byCell = Array.init size (fun _ -> ResizeArray<int * bigint>())
        let mutable possible = true

        for index in 0 .. shapes.Length - 1 do
            if originalCounts.[index] > 0 then
                let placements = HashSet<bigint>()

                for variant in orientations shapes.[index] do
                    let w = variant |> Array.map fst |> Array.max |> (+) 1
                    let h = variant |> Array.map snd |> Array.max |> (+) 1

                    for y in 0 .. height - h do
                        for x in 0 .. width - w do
                            let mask =
                                variant
                                |> Array.fold (fun mask (dx, dy) -> mask ||| (1I <<< ((y + dy) * width + x + dx))) 0I

                            placements.Add mask |> ignore

                if placements.Count = 0 then
                    possible <- false

                for mask in placements |> Seq.sort do
                    for cell in 0 .. size - 1 do
                        if mask &&& (1I <<< cell) <> 0I then
                            byCell.[cell].Add(index, mask)

        if not possible then
            false
        else
            let counts = Array.copy originalCounts
            let failed = HashSet<bigint * int list>()

            let rec pack blocked slack remaining =
                if remaining = 0 then
                    true
                else
                    let key = blocked, Array.toList counts

                    if failed.Contains key then
                        false
                    else
                        let mutable cell = 0

                        while cell < size && blocked &&& (1I <<< cell) <> 0I do
                            cell <- cell + 1

                        if cell = size then
                            false
                        else
                            let mutable answer = false
                            let mutable i = 0

                            while not answer && i < byCell.[cell].Count do
                                let index, mask = byCell.[cell].[i]

                                if counts.[index] > 0 && blocked &&& mask = 0I then
                                    counts.[index] <- counts.[index] - 1
                                    answer <- pack (blocked ||| mask) slack (remaining - 1)
                                    counts.[index] <- counts.[index] + 1

                                i <- i + 1

                            if not answer && slack > 0 then
                                answer <- pack (blocked ||| (1I <<< cell)) (slack - 1) remaining

                            if not answer then
                                failed.Add key |> ignore

                            answer

            pack 0I (size - int area) pieces

let solve (source: string) =
    let shapes = ResizeArray<(int * int) array>()
    let regions = ResizeArray<string>()

    for block in Regex.Split(source.Replace("\r", "").Trim(), @"\n\s*\n") do
        let lines = block.Split('\n')

        if Regex.IsMatch(lines.[0], @"^\d+:$") then
            if int (lines.[0].TrimEnd(':')) <> shapes.Count || lines.Length < 2 then
                failwith "invalid shape index"

            let rows = lines.[1..]

            if
                rows
                |> Array.exists (fun row ->
                    row.Length <> rows.[0].Length
                    || (row |> Seq.exists (fun c -> c <> '#' && c <> '.')))
            then
                failwith "invalid shape"

            let cells =
                [| for y in 0 .. rows.Length - 1 do
                       for x in 0 .. rows.[y].Length - 1 do
                           if rows.[y].[x] = '#' then
                               yield x, y |]

            if cells.Length = 0 then
                failwith "empty shape"

            let left = cells |> Array.map fst |> Array.min
            let top = cells |> Array.map snd |> Array.min
            shapes.Add(cells |> Array.map (fun (x, y) -> x - left, y - top))
        else
            regions.AddRange lines

    if shapes.Count = 0 then
        failwith "missing shapes"

    regions
    |> Seq.sumBy (fun line ->
        let m = Regex.Match(line.Trim(), @"^(\d+)x(\d+):\s*(\d+(?:\s+\d+)*)$")

        if not m.Success then
            failwith "invalid region"

        let counts = Regex.Split(m.Groups.[3].Value, @"\s+") |> Array.map int

        if fits (shapes.ToArray()) (int m.Groups.[1].Value) (int m.Groups.[2].Value) counts then
            1
        else
            0)

let cup = [| 0, 0; 1, 0; 2, 0; 0, 1; 0, 2; 1, 2; 2, 2 |]
assert (fits [| cup |] 4 4 [| 2 |])
assert (not (fits [| cup |] 3 5 [| 2 |]))
assert (fits [| [| 0, 0; 1, 0; 2, 0 |] |] 1 3 [| 1 |])
assert ((orientations [| 0, 0; 0, 1; 0, 2; 1, 2 |]).Length = 8)
assert (solve "0:\n##\n\n2x2: 2\n1x3: 2\n" = 1)
printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))
