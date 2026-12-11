module Solver

#load "../Intcode.fsx"
open System.Collections.Generic

let paint program initial =
    let vm = Intcode.create program
    let panels = Dictionary<int * int, int64>()
    let painted = HashSet<int * int>()
    panels.[(0, 0)] <- initial
    let mutable x, y, direction = 0, 0, 0
    let mutable pending: int64 option = None
    let mutable finished = false
    let directions = [| 0, -1; 1, 0; 0, 1; -1, 0 |]

    while not finished do
        match Intcode.run vm with
        | Intcode.Halted ->
            if pending.IsSome then
                failwith "Incomplete paint pair"

            finished <- true
        | Intcode.Blocked ->
            if pending.IsSome then
                failwith "Input during paint pair"

            vm.Inputs.Enqueue(
                match panels.TryGetValue((x, y)) with
                | true, n -> n
                | _ -> 0L
            )
        | Intcode.Output value ->
            if value <> 0L && value <> 1L then
                failwith "Invalid paint or turn"

            match pending with
            | None -> pending <- Some value
            | Some colour ->
                panels.[(x, y)] <- colour
                painted.Add((x, y)) |> ignore
                direction <- (direction + (if value = 1L then 1 else 3)) % 4
                let dx, dy = directions.[direction]
                x <- x + dx
                y <- y + dy
                pending <- None
        | Intcode.Running -> ()

    panels, painted

let render (panels: Dictionary<int * int, int64>) =
    let white =
        panels
        |> Seq.filter (fun kv -> kv.Value = 1L)
        |> Seq.map (fun kv -> kv.Key)
        |> Set.ofSeq

    if white.IsEmpty then
        ""
    else
        let xs, ys = white |> Set.toArray |> Array.unzip

        [| for y in Array.min ys .. Array.max ys ->
               System
                   .String([| for x in Array.min xs .. Array.max xs -> if white.Contains((x, y)) then '#' else ' ' |])
                   .TrimEnd() |]
        |> String.concat "\n"

let solve text part =
    let panels, painted = paint (Intcode.parse text) (if part = 2 then 1L else 0L)
    if part = 1 then string painted.Count else render panels

let selfTest () =
    let panels, painted =
        paint [ 3L; 100L; 104L; 1L; 104L; 1L; 3L; 100L; 104L; 1L; 104L; 0L; 99L ] 0L

    assert (painted.Count = 2 && render panels = "##")
    assert (render (fst (paint [ 104L; 0L; 104L; 0L; 99L ] 1L)) = "")
    assert ((snd (paint [ 99L ] 1L)).Count = 0)
