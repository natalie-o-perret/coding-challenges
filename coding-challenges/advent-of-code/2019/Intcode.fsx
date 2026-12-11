module Intcode

open System
open System.Collections.Generic
open Microsoft.FSharp.Core.Operators.Checked

type Event =
    | Output of int64
    | Blocked
    | Halted
    | Running

type Vm =
    { Memory: Dictionary<int64, int64>
      Inputs: Queue<int64>
      mutable Ip: int64
      mutable Base: int64
      mutable Halted: bool }

let parse (source: string) =
    source.Trim().Split(',')
    |> Array.map (fun word -> Int64.Parse(word.Trim(), Globalization.CultureInfo.InvariantCulture))

let create (program: seq<int64>) =
    let memory = Dictionary<int64, int64>()
    program |> Seq.iteri (fun i value -> memory[int64 i] <- value)

    { Memory = memory
      Inputs = Queue<int64>()
      Ip = 0L
      Base = 0L
      Halted = false }

let copy vm =
    { Memory = Dictionary<int64, int64>(vm.Memory)
      Inputs = Queue<int64>(vm.Inputs)
      Ip = vm.Ip
      Base = vm.Base
      Halted = vm.Halted }

let read vm address =
    if address < 0L then
        invalidOp "negative Intcode address"

    match vm.Memory.TryGetValue address with
    | true, value -> value
    | _ -> 0L

let write vm address value =
    if address < 0L then
        invalidOp "negative Intcode address"

    vm.Memory[address] <- value

let private address vm instruction offset writing =
    let divisor =
        match offset with
        | 1 -> 100L
        | 2 -> 1000L
        | 3 -> 10000L
        | _ -> invalidArg "offset" "invalid offset"

    let raw = read vm (vm.Ip + int64 offset)

    let result =
        match instruction / divisor % 10L with
        | 0L -> raw
        | 2L -> vm.Base + raw
        | 1L when not writing -> vm.Ip + int64 offset
        | _ -> invalidOp "invalid Intcode parameter mode"

    if result < 0L then
        invalidOp "negative Intcode address"

    result

let runLimited budget vm =
    let mutable result = if vm.Halted then Some Halted else None
    let mutable steps = 0L

    while result.IsNone && steps < budget do
        let instruction = read vm vm.Ip

        if instruction < 0L then
            invalidOp "negative Intcode instruction"

        let opcode = instruction % 100L

        let value offset =
            read vm (address vm instruction offset false)

        steps <- steps + 1L

        match opcode with
        | 99L ->
            vm.Halted <- true
            result <- Some Halted
        | 1L
        | 2L
        | 7L
        | 8L ->
            let a, b = value 1, value 2
            let target = address vm instruction 3 true

            let v =
                match opcode with
                | 1L -> a + b
                | 2L -> a * b
                | 7L -> if a < b then 1L else 0L
                | _ -> if a = b then 1L else 0L

            write vm target v
            vm.Ip <- vm.Ip + 4L
        | 3L ->
            let target = address vm instruction 1 true

            if vm.Inputs.Count = 0 then
                result <- Some Blocked
            else
                write vm target (vm.Inputs.Dequeue())
                vm.Ip <- vm.Ip + 2L
        | 4L ->
            let v = value 1
            vm.Ip <- vm.Ip + 2L
            result <- Some(Output v)
        | 5L
        | 6L ->
            let a, b = value 1, value 2

            if (a <> 0L) = (opcode = 5L) then
                if b < 0L then
                    invalidOp "negative Intcode jump"

                vm.Ip <- b
            else
                vm.Ip <- vm.Ip + 3L
        | 9L ->
            vm.Base <- vm.Base + value 1
            vm.Ip <- vm.Ip + 2L
        | _ -> invalidOp (sprintf "invalid Intcode opcode %d" opcode)

    Option.defaultValue Running result

let rec run vm =
    match runLimited Int64.MaxValue vm with
    | Running -> run vm
    | result -> result

let execute program inputs =
    let vm = create program

    for value in inputs do
        vm.Inputs.Enqueue value

    let outputs = ResizeArray<int64>()
    let mutable complete = false

    while not complete do
        match run vm with
        | Output value -> outputs.Add value
        | Halted -> complete <- true
        | _ -> invalidOp "Intcode requested more input"

    outputs.ToArray()

let selfTest () =
    let compare =
        parse
            "3,21,1008,21,8,20,1005,20,22,107,8,21,20,1006,20,31,1106,0,36,98,0,0,1002,21,125,20,4,20,1105,1,46,104,999,1105,1,46,1101,1000,1,20,4,20,1105,1,46,98,99"

    for input, expected in [ 7L, 999L; 8L, 1000L; 9L, 1001L ] do
        assert (execute compare [ input ] = [| expected |])

    let queued = create [ 3L; 0L; 3L; 1L; 4L; 0L; 4L; 1L; 99L ]
    queued.Inputs.Enqueue 42L
    queued.Inputs.Enqueue 9L
    let copied = copy queued
    assert (run queued = Output 42L && run copied = Output 42L)
    assert (run queued = Output 9L && run copied = Output 9L)
    let quine = parse "109,1,204,-1,1001,100,1,100,1008,100,16,101,1006,101,0,99"
    assert (execute quine [] = quine)
    assert (execute (parse "1102,34915192,34915192,7,4,7,99,0") [] = [| 1219070632396864L |])
    let vm = create (parse "109,1000000000,203,7,204,7,99")
    assert (run vm = Blocked)
    let branch = copy vm
    vm.Inputs.Enqueue 42L
    branch.Inputs.Enqueue 9L
    assert (run vm = Output 42L)
    assert (run branch = Output 9L)
    assert (run vm = Halted && run vm = Halted)
    assert (execute [ 4L; 1000000000L; 99L ] [] = [| 0L |])
    assert (runLimited 10L (create [ 1105L; 1L; 0L ]) = Running)

    for bad in [ [ 42L ]; [ 103L; 0L; 99L ]; [ 109L; -1L; 204L; 0L; 99L ]; [ 1105L; 1L; -1L ] ] do
        let mutable rejected = false

        try
            run (create bad) |> ignore
        with :? InvalidOperationException ->
            rejected <- true

        assert rejected
