#load "../Intcode.fsx"
open Intcode

let rec permutations values =
    seq {
        match values with
        | [] -> yield []
        | _ ->
            for value in values do
                for tail in permutations (List.filter ((<>) value) values) do
                    yield value :: tail
    }

let signal program phases feedback =
    if not feedback then
        phases
        |> List.fold (fun value phase -> execute program [ phase; value ] |> Array.last) 0L
    else
        let machines =
            phases
            |> List.map (fun phase ->
                let vm = create program in
                vm.Inputs.Enqueue phase
                vm)
            |> List.toArray

        machines[0].Inputs.Enqueue 0L
        let mutable last = None

        while not machines[4].Halted do
            let mutable progress = false

            for i in 0..4 do
                if not machines[i].Halted then
                    match run machines[i] with
                    | Output value ->
                        machines[(i + 1) % 5].Inputs.Enqueue value

                        if i = 4 then
                            last <- Some value

                        progress <- true
                    | Halted -> progress <- true
                    | Blocked
                    | Running -> ()

            if not progress && not machines[4].Halted then
                failwith "amplifier deadlock"

        last |> Option.defaultWith (fun () -> failwith "no feedback output")

let solve text part =
    let program = parse text

    permutations (if part = 1 then [ 0L .. 4L ] else [ 5L .. 9L ])
    |> Seq.map (fun phases -> signal program phases (part = 2))
    |> Seq.max

let check () =
    solve "3,15,3,16,1002,16,10,16,1,16,15,15,4,15,99,0,0" 1 = 43210L
    && solve "3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5" 2 = 139629729L
