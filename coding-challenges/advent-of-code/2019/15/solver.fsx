module Solver

#load "../Intcode.fsx"
open System.Collections.Generic
let directions = [| 0, -1; 0, 1; -1, 0; 1, 0 |]

let move vm command =
    let vm = Intcode.copy vm
    vm.Inputs.Enqueue command

    let status =
        match Intcode.run vm with
        | Intcode.Output n when n >= 0L && n <= 2L -> int n
        | _ -> failwith "Invalid droid response"

    match Intcode.run vm with
    | Intcode.Blocked -> ()
    | _ -> failwith "Droid did not wait for command"

    vm, status

let explore program =
    let tiles = Dictionary<int * int, int>()
    let queue = Queue<(int * int) * Intcode.Vm * int>()
    tiles.[(0, 0)] <- 1
    queue.Enqueue(((0, 0), Intcode.create program, 0))
    let mutable oxygen = None

    while queue.Count > 0 do
        let (x, y), vm, steps = queue.Dequeue()

        for k in 0..3 do
            let dx, dy = directions.[k]
            let p = x + dx, y + dy

            if not (tiles.ContainsKey p) then
                let following, status = move vm (int64 (k + 1))
                tiles.[p] <- status

                if status <> 0 then
                    queue.Enqueue((p, following, steps + 1))

                if status = 2 then
                    if oxygen.IsSome then
                        failwith "Multiple oxygen systems"

                    oxygen <- Some(p, steps + 1)

    let p, distance =
        oxygen |> Option.defaultWith (fun () -> failwith "No oxygen system")

    tiles, p, distance

let fill (tiles: Dictionary<int * int, int>) oxygen =
    let queue = Queue<(int * int) * int>()
    let seen = HashSet<int * int>()
    queue.Enqueue((oxygen, 0))
    seen.Add oxygen |> ignore
    let mutable longest = 0

    while queue.Count > 0 do
        let (x, y), steps = queue.Dequeue()
        longest <- max longest steps

        for dx, dy in directions do
            let p = x + dx, y + dy

            match tiles.TryGetValue p with
            | true, tile when tile <> 0 && seen.Add p -> queue.Enqueue((p, steps + 1))
            | _ -> ()

    longest

let solve text part =
    let tiles, oxygen, distance = explore (Intcode.parse text)
    string (if part = 1 then distance else fill tiles oxygen)

let selfTest () =
    let program =
        [ 3L
          200L
          1008L
          201L
          0L
          202L
          1005L
          202L
          21L
          1008L
          200L
          2L
          202L
          1005L
          202L
          42L
          104L
          0L
          1105L
          1L
          0L
          1008L
          200L
          1L
          202L
          1005L
          202L
          33L
          104L
          0L
          1105L
          1L
          0L
          1101L
          1L
          0L
          201L
          104L
          2L
          1105L
          1L
          0L
          1101L
          0L
          0L
          201L
          104L
          1L
          1105L
          1L
          0L ]

    let tiles, oxygen, distance = explore program
    assert (distance = 1 && oxygen = (0, -1) && tiles.Count = 8)
    assert (fill tiles oxygen = 1)
