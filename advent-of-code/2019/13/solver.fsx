module Solver

#load "../Intcode.fsx"
open System.Collections.Generic

let play program free =
    let vm = Intcode.create program

    if free then
        vm.Memory.[0L] <- 2L

    let tiles = Dictionary<int64 * int64, int64>()
    let pending = ResizeArray<int64>()
    let mutable score, ball, paddle = 0L, 0L, 0L
    let mutable finished = false

    while not finished do
        match Intcode.run vm with
        | Intcode.Halted ->
            if pending.Count <> 0 then
                failwith "Incomplete tile"

            finished <- true
        | Intcode.Blocked ->
            if not free || pending.Count <> 0 then
                failwith "Unexpected joystick input"

            vm.Inputs.Enqueue(int64 (compare ball paddle))
        | Intcode.Output value ->
            pending.Add value

            if pending.Count = 3 then
                let x, y, tile = pending.[0], pending.[1], pending.[2]

                if x = -1L && y = 0L then
                    score <- tile
                else
                    if x < 0L || y < 0L || tile < 0L || tile > 4L then
                        failwith "Invalid tile"

                    tiles.[(x, y)] <- tile

                    if tile = 3L then
                        paddle <- x

                    if tile = 4L then
                        ball <- x

                pending.Clear()
        | Intcode.Running -> ()

    (tiles.Values |> Seq.filter ((=) 2L) |> Seq.length), score

let solve text part =
    let blocks, score = play (Intcode.parse text) (part = 2)
    if part = 1 then string blocks else string score

let selfTest () =
    assert (play [ 104L; 0L; 104L; 0L; 104L; 2L; 104L; 0L; 104L; 0L; 104L; 0L; 99L ] false = (0, 0L))

    assert
        (play
            [ 2L
              50L
              51L
              52L
              104L
              2L
              104L
              0L
              104L
              4L
              3L
              53L
              104L
              -1L
              104L
              0L
              4L
              53L
              99L ]
            true = (0, 1L))
