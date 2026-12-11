module Vm

open System
open System.Text.RegularExpressions

type Operand =
    | Register of int
    | Literal of int64

type Instruction = string * Operand * Operand

let parse (source: string) =
    let operand (token: string) =
        if Regex.IsMatch(token, "^[a-z]$") then
            Register(int token[0] - int 'a')
        elif Regex.IsMatch(token, "^[+-]?[0-9]+$") then
            Literal(Int64.Parse token)
        else
            invalidArg "source" "Invalid operand"

    source.Split('\n')
    |> Array.filter (String.IsNullOrWhiteSpace >> not)
    |> Array.map (fun line ->
        let parts = line.Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries)
        let op = parts[0]

        if not (List.contains op [ "snd"; "rcv"; "set"; "add"; "sub"; "mul"; "mod"; "jgz"; "jnz" ]) then
            invalidArg "source" "Invalid instruction"

        let unary = op = "snd" || op = "rcv"

        if parts.Length <> (if unary then 2 else 3) then
            invalidArg "source" "Invalid instruction arity"

        let x = operand parts[1]

        if List.contains op [ "set"; "add"; "sub"; "mul"; "mod" ] then
            match x with
            | Literal _ -> invalidArg "source" "Destination must be a register"
            | _ -> ()

        op, x, (if unary then Literal 0L else operand parts[2]))

let value (registers: int64 array) =
    function
    | Register r -> registers[r]
    | Literal n -> n

let add (a: int64) (b: int64) = Checked.(+) a b
let sub (a: int64) (b: int64) = Checked.(-) a b
let mul (a: int64) (b: int64) = Checked.(*) a b

let advance (op, x, y) (registers: int64 array) ip =
    let a, b = value registers x, value registers y

    let store n =
        match x with
        | Register r -> registers[r] <- n
        | _ -> invalidArg "source" "Invalid destination"

    let mutable step = 1L

    match op with
    | "set" -> store b
    | "add" -> store (add a b)
    | "sub" -> store (sub a b)
    | "mul" -> store (mul a b)
    | "mod" ->
        if b = 0L then
            invalidArg "source" "Modulo by zero"

        store (if a = Int64.MinValue && b = -1L then 0L else a % b)
    | "jgz" ->
        if a > 0L then
            step <- b
    | "jnz" ->
        if a <> 0L then
            step <- b
    | _ -> invalidArg "source" "Unexpected message instruction"

    add ip step

let recover source =
    let program = parse source
    let registers = Array.zeroCreate<int64> 26
    let mutable ip = 0L
    let mutable sound = None
    let mutable answer = None

    while ip >= 0L && ip < int64 program.Length && answer.IsNone do
        let op, x, y = program[int ip]

        match op with
        | "snd" ->
            sound <- Some(value registers x)
            ip <- add ip 1L
        | "rcv" ->
            if value registers x <> 0L then
                answer <-
                    Some(
                        sound
                        |> Option.defaultWith (fun () -> invalidArg "source" "Recovery before sound")
                    )

            ip <- add ip 1L
        | _ -> ip <- advance (op, x, y) registers ip

    answer
    |> Option.defaultWith (fun () -> invalidArg "source" "Program terminated without recovery")

let duet source =
    let program = parse source

    if
        program
        |> Array.exists (function
            | "rcv", Literal _, _ -> true
            | _ -> false)
    then
        invalidArg "source" "Receive destination must be a register"

    let registers =
        Array.init 2 (fun p ->
            let r = Array.zeroCreate<int64> 26 in
            r[int 'p' - int 'a'] <- int64 p
            r)

    let queues = Array.init 2 (fun _ -> Collections.Generic.Queue<int64>())
    let ips = [| 0L; 0L |]
    let sent = [| 0L; 0L |]
    let mutable running = true

    while running do
        let mutable progress = false

        for p in 0..1 do
            let ip = ips[p]

            if ip >= 0L && ip < int64 program.Length then
                let op, x, y = program[int ip]

                match op with
                | "rcv" when queues[p].Count = 0 -> ()
                | "rcv" ->
                    match x with
                    | Register r -> registers[p][r] <- queues[p].Dequeue()
                    | _ -> failwith "Invalid destination"

                    ips[p] <- add ip 1L
                    progress <- true
                | "snd" ->
                    queues[1 - p].Enqueue(value registers[p] x)
                    sent[p] <- add sent[p] 1L
                    ips[p] <- add ip 1L
                    progress <- true
                | _ ->
                    ips[p] <- advance (op, x, y) registers[p] ip
                    progress <- true

        running <- progress

    sent[1]

let execute (program: Instruction array) initial =
    if program |> Array.exists (fun (op, _, _) -> op = "snd" || op = "rcv") then
        invalidArg "source" "Message instruction in coprocessor"

    let registers = Array.zeroCreate<int64> 26
    registers[0] <- initial
    let mutable ip = 0L
    let mutable count = 0L

    while ip >= 0L && ip < int64 program.Length do
        let (op, _, _) as instruction = program[int ip]

        if op = "mul" then
            count <- add count 1L

        ip <- advance instruction registers ip

    count, registers[int 'h' - int 'a']

let mulCount source = execute (parse source) 0L |> fst

let template =
    """set b 0
set c b
jnz a 2
jnz 1 5
mul b 0
sub b 0
set c b
sub c 0
set f 1
set d 2
set e 2
set g d
mul g e
sub g b
jnz g 2
set f 0
sub e -1
set g e
sub g b
jnz g -8
sub d -1
set g d
sub g b
jnz g -13
jnz f 2
sub h -1
set g b
sub g c
jnz g 2
jnz 1 3
sub b 0
jnz 1 -23"""
    |> parse

let composite n =
    let mutable d = 2L

    while d <= n / d && n % d <> 0L do
        d <- add d 1L

    d <= n / d

let coprocessor source =
    let program = parse source
    let varying = Set.ofList [ 0; 4; 5; 7; 30 ]

    let matches =
        program.Length = template.Length
        && (program
            |> Array.mapi (fun i (op, x, y) ->
                let top, tx, ty = template[i]

                let validY =
                    if varying.Contains i then
                        match y with
                        | Literal _ -> true
                        | _ -> false
                    else
                        y = ty

                op = top && x = tx && validY)
            |> Array.forall id)

    let literal i =
        let _, _, y = program[i] in

        match y with
        | Literal n -> n
        | _ -> failwith "Expected literal"

    // Negation can overflow even when the program exits before the increment.
    if matches && literal 30 <> Int64.MinValue then
        let start = sub (mul (literal 0) (literal 4)) (literal 5)
        let finish = sub start (literal 7)
        let step = sub 0L (literal 30)
        // The entire template and terminating bounds prove the factor-loop rewrite.
        if start >= 3L && finish >= start && step > 0L && sub finish start % step = 0L then
            let mutable n = start
            let mutable count = 0L
            let mutable doneLoop = false

            while not doneLoop do
                if composite n then
                    count <- add count 1L

                if n = finish then doneLoop <- true else n <- add n step

            count
        else
            execute program 1L |> snd
    else
        execute program 1L |> snd
