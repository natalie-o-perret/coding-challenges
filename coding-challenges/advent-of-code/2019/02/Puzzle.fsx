#load "../Intcode.fsx"
open Intcode

let alarm program noun verb =
    let vm = create program
    vm.Memory[1L] <- noun
    vm.Memory[2L] <- verb
    let mutable result = None

    while result.IsNone do
        match run vm with
        | Halted -> result <- Some vm.Memory[0L]
        | Blocked -> failwith "unexpected input"
        | Output _
        | Running -> ()

    result.Value

let search program target =
    seq {
        for noun in 0L .. 99L do
            for verb in 0L .. 99L do
                yield noun, verb
    }
    |> Seq.find (fun (n, v) -> alarm program n v = target)
    |> fun (n, v) -> 100L * n + v

let solve text part =
    let program = parse text

    if part = 1 then
        alarm program 12L 2L
    else
        search program 19690720L

let check () =
    alarm [ 1L; 0L; 0L; 0L; 99L ] 0L 0L = 2L
    && search [ 1L; 0L; 0L; 0L; 99L ] 2L = 0L
