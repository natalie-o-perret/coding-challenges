module Day

#load "../Intcode.fsx"

open System.Collections.Generic

let network program part2 count =
    if count <= 0 then
        failwith "Empty network"

    let machines =
        Array.init count (fun i ->
            let vm = Intcode.create program in
            vm.Inputs.Enqueue(int64 i)
            vm)

    let buffers = Array.init count (fun _ -> ResizeArray<int64>())
    let mutable nat = None
    let mutable lastY = None
    let mutable result = None

    while result.IsNone do
        let mutable activity = false

        for i in 0 .. count - 1 do
            let vm = machines[i]
            activity <- activity || vm.Inputs.Count > 0
            let mutable fedIdle = false
            let mutable doneNic = false

            while not doneNic && result.IsNone do
                match Intcode.run vm with
                | Intcode.Output value ->
                    activity <- true
                    buffers[i].Add value

                    if buffers[i].Count = 3 then
                        let target, x, y = buffers[i][0], buffers[i][1], buffers[i][2]
                        buffers[i].Clear()

                        if target = 255L then
                            if part2 then nat <- Some(x, y) else result <- Some y
                        elif target >= 0L && target < int64 count then
                            machines[int target].Inputs.Enqueue x
                            machines[int target].Inputs.Enqueue y
                        else
                            failwith "Invalid packet address"
                | Intcode.Blocked ->
                    if fedIdle then
                        doneNic <- true
                    else
                        vm.Inputs.Enqueue -1L
                        fedIdle <- true
                | Intcode.Halted -> failwith "NIC halted"
                | Intcode.Running -> ()

        if
            result.IsNone
            && not activity
            && (machines |> Array.forall (fun vm -> vm.Inputs.Count = 0))
            && (buffers |> Array.forall (fun b -> b.Count = 0))
        then
            match nat with
            | Some(x, y) ->
                machines[0].Inputs.Enqueue x
                machines[0].Inputs.Enqueue y

                if lastY = Some y then
                    result <- Some y

                lastY <- Some y
            | None -> ()

    result.Value

let answer text part2 = network (Intcode.parse text) part2 50

let checks () =
    Intcode.selfTest ()

    let program =
        Intcode.parse
            "3,100,104,255,4,100,4,100,3,101,1008,101,-1,102,1005,102,8,3,103,104,255,1001,101,1,101,4,101,4,103,1105,1,8"

    assert (network program false 2 = 0L)
    assert (network program true 2 = 1L)
    assert (network program true 1 = 0L)
