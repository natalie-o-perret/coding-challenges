open System.Collections.Generic
open System.Text.RegularExpressions

let solve (text: string) part =
    let code =
        text.Replace("\r\n", "\n").TrimEnd('\n').Split('\n')
        |> Array.map (fun line ->
            let m = Regex.Match(line, "^(acc|jmp|nop) ([+-][0-9]+)$")

            if not m.Success then
                failwith "invalid instruction"

            m.Groups[1].Value, bigint.Parse m.Groups[2].Value)

    let run flip =
        let seen = HashSet<bigint>()
        let mutable pc = 0I
        let mutable acc = 0I

        while pc >= 0I && pc < bigint code.Length && seen.Add pc do
            let op, n = code[int pc]

            let op =
                if int pc = flip then
                    if op = "jmp" then "nop" else "jmp"
                else
                    op

            if op = "acc" then
                acc <- acc + n

            pc <- pc + (if op = "jmp" then n else 1I)

        pc = bigint code.Length, acc, pc

    if part = 1 then
        let _, acc, pc = run -1

        if pc < 0I || pc > bigint code.Length then
            failwith "invalid program counter"

        acc
    else
        code
        |> Array.mapi (fun i (op, _) -> i, op)
        |> Array.tryPick (fun (i, op) ->
            if op = "acc" then
                None
            else
                let done', acc, _ = run i in if done' then Some acc else None)
        |> Option.defaultWith (fun () -> failwith "no repair")
