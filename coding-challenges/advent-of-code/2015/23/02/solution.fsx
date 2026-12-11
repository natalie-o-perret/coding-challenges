open System
open System.IO

type Instruction =
    | Hlf of int
    | Tpl of int
    | Inc of int
    | Jmp of int64
    | Jie of int * int64
    | Jio of int * int64

let register =
    function
    | "a" -> 0
    | "b" -> 1
    | _ -> failwith "Invalid register"

let execute (source: string) (initialA: bigint) =
    let program =
        source.Split('\n')
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            match line.Replace(",", " ").Split([| ' '; '\t'; '\r' |], StringSplitOptions.RemoveEmptyEntries) with
            | [| "hlf"; r |] -> Hlf(register r)
            | [| "tpl"; r |] -> Tpl(register r)
            | [| "inc"; r |] -> Inc(register r)
            | [| "jmp"; offset |] -> Jmp(int64 offset)
            | [| "jie"; r; offset |] -> Jie(register r, int64 offset)
            | [| "jio"; r; offset |] -> Jio(register r, int64 offset)
            | _ -> failwith "Invalid instruction")

    if initialA < 0I then
        failwith "Negative register"

    let registers = [| initialA; 0I |]
    let mutable ip = 0L

    while ip >= 0L && ip < int64 program.Length do
        let mutable step = 1L

        match program[int ip] with
        | Hlf r -> registers[r] <- registers[r] / 2I
        | Tpl r -> registers[r] <- registers[r] * 3I
        | Inc r -> registers[r] <- registers[r] + 1I
        | Jmp offset -> step <- offset
        | Jie(r, offset) when registers[r] % 2I = 0I -> step <- offset
        | Jio(r, offset) when registers[r] = 1I -> step <- offset
        | _ -> ()

        ip <- ip + step

    registers[0], registers[1]

assert (execute "inc a\njio a, +2\ntpl a\ninc a\n" 0I = (2I, 0I))
assert (execute "inc a\ntpl a\ninc a\nhlf a\njio a, +2\njmp -2\ninc b\n" 0I = (1I, 1I))
assert (execute "jie a, +2\ninc b\ninc b\n" 0I = (0I, 1I))
assert (execute "jie a, +2\ninc b\ninc b\n" 1I = (1I, 2I))
assert (execute "jmp -1\ninc b\n" 0I = (0I, 0I))
assert (execute "jio a, +2\ninc b\ninc b\n" 0I = (0I, 2I))
assert (execute "jio a, +2\ninc b\ninc b\n" 1I = (1I, 1I))
printfn "F#: %A" (execute (File.ReadAllText("../input.txt")) 1I |> snd)
