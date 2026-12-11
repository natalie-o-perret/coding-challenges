module Jigsaw

open System
open System.Collections.Generic
open System.Numerics

type Variant =
    { Tile: int
      Id: bigint
      Grid: string array
      Top: string
      Bottom: string
      Left: string
      Right: string }

let rotate (grid: string array) =
    Array.init grid.[0].Length (fun x -> String(Array.init grid.Length (fun y -> grid.[grid.Length - 1 - y].[x])))

let orientations (grid: string array) =
    [| for original in
           [| grid
              grid |> Array.map (fun row -> String(row.ToCharArray() |> Array.rev)) |] do
           let mutable image = original

           for _ in 1..4 do
               yield image
               image <- rotate image |]

let arrange (source: string) =
    let blocks = source.Replace("\r\n", "\n").Trim().Split("\n\n")
    let all = ResizeArray<Variant>()
    let ids = HashSet<bigint>()
    let byTop = Dictionary<string, ResizeArray<int>>()
    let byLeft = Dictionary<string, ResizeArray<int>>()
    let mutable size = 0

    let add (index: Dictionary<string, ResizeArray<int>>) edge value =
        if not (index.ContainsKey edge) then
            index.[edge] <- ResizeArray()

        index.[edge].Add value

    for tile in 0 .. blocks.Length - 1 do
        let lines = blocks.[tile].Split('\n')
        let header = lines.[0]

        if not (header.StartsWith("Tile ") && header.EndsWith(":")) then
            failwith "Expected Tile <positive id>:"

        let label = header.Substring(5, header.Length - 6)

        if label.Length = 0 || (label |> Seq.exists (fun c -> c < '0' || c > '9')) then
            failwith "Invalid tile id"

        let id = BigInteger.Parse label

        if id <= 0I || not (ids.Add id) then
            failwith "Invalid or duplicate tile id"

        let grid = lines.[1..]

        if grid.Length < 3 || (size <> 0 && size <> grid.Length) then
            failwith "Tile dimensions differ or smaller than 3"

        size <- grid.Length

        if
            grid
            |> Array.exists (fun row -> row.Length <> size || (row |> Seq.exists (fun c -> c <> '.' && c <> '#')))
        then
            failwith "Tiles must be square . and # grids"

        for image in orientations grid do
            let v =
                { Tile = tile
                  Id = id
                  Grid = image
                  Top = image.[0]
                  Bottom = image.[size - 1]
                  Left = String(image |> Array.map (fun row -> row.[0]))
                  Right = String(image |> Array.map (fun row -> row.[size - 1])) }

            add byTop v.Top all.Count
            add byLeft v.Left all.Count
            all.Add v

    let width = int (sqrt (float blocks.Length))

    if width * width <> blocks.Length then
        failwith "Expected square tile count"

    let placed = Array.zeroCreate<Variant> blocks.Length
    let used = Array.zeroCreate<bool> blocks.Length

    let lookup (index: Dictionary<string, ResizeArray<int>>) edge =
        match index.TryGetValue edge with
        | true, values -> values :> seq<int>
        | _ -> Seq.empty

    let rec search position =
        if position = placed.Length then
            true
        else
            let candidates =
                if position % width <> 0 then
                    lookup byLeft placed.[position - 1].Right
                elif position >= width then
                    lookup byTop placed.[position - width].Bottom
                else
                    seq { 0 .. all.Count - 1 }

            candidates
            |> Seq.exists (fun index ->
                let v = all.[index]

                if
                    used.[v.Tile]
                    || (position >= width && v.Top <> placed.[position - width].Bottom)
                then
                    false
                else
                    used.[v.Tile] <- true
                    placed.[position] <- v

                    if search (position + 1) then
                        true
                    else
                        used.[v.Tile] <- false
                        false)

    if not (search 0) then
        failwith "No complete tile arrangement"

    placed, width

let monster =
    [| "                  # "; "#    ##    ##    ###"; " #  #  #  #  #  #   " |]

let monsterCells (image: string array) =
    let covered = HashSet<int * int>()

    for y in 0 .. image.Length - 3 do
        for x in 0 .. image.[0].Length - 20 do
            let cells =
                [| for dy in 0..2 do
                       for dx in 0..19 do
                           if monster.[dy].[dx] = '#' then
                               yield y + dy, x + dx |]

            if cells |> Array.forall (fun (r, c) -> image.[r].[c] = '#') then
                covered.UnionWith cells

    covered

let roughness (image: string array) =
    (image |> Array.sumBy (fun row -> row |> Seq.filter ((=) '#') |> Seq.length))
    - (orientations image
       |> Array.map (fun grid -> (monsterCells grid).Count)
       |> Array.max)

let solve source part =
    let placed, width = arrange source

    if part = 1 then
        [| 0; width - 1; placed.Length - width; placed.Length - 1 |]
        |> Array.fold (fun product index -> product * placed.[index].Id) 1I
        |> string
    elif part = 2 then
        let size = placed.[0].Grid.Length

        [| for row in 0 .. width - 1 do
               for y in 1 .. size - 2 do
                   yield
                       String.Concat(
                           [| for column in 0 .. width - 1 ->
                                  placed.[row * width + column].Grid.[y].Substring(1, size - 2) |]
                       ) |]
        |> roughness
        |> string
    else
        invalidArg "part" "Part must be 1 or 2"

let check () =
    let tiny =
        [| for id in 1..4 -> sprintf "Tile %d:\n...\n.#.\n..." id |]
        |> String.concat "\n\n"

    assert (solve tiny 1 = "24")
    assert (solve tiny 2 = "4")
    let image = Array.init 3 (fun _ -> Array.create 21 '.')

    for offset in 0..1 do
        for y in 0..2 do
            for x in 0..19 do
                if monster.[y].[x] = '#' then
                    image.[y].[x + offset] <- '#'

    let grid = image |> Array.map String
    assert ((monsterCells grid).Count > 15)
    assert (roughness grid = 0)
    let rectangle = [| "#.."; ".##" |]
    assert (rotate (rotate (rotate (rotate rectangle))) = rectangle)
