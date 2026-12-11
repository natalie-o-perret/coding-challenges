module Solver

open System
open System.Collections.Generic
open System.Text.RegularExpressions

let run (program: int array) a0 b0 c0 cap =
    let mutable a = a0
    let mutable b = b0
    let mutable c = c0
    let mutable ip = 0
    let output = ResizeArray<int>()
    let seen = HashSet<int * uint64 * uint64 * uint64>()
    let mutable valid = true

    while ip < program.Length && valid do
        if not (seen.Add(ip, a, b, c)) then
            valid <- false
        else
            if ip + 1 >= program.Length then
                failwith "Truncated instruction"

            let op, v = program.[ip], program.[ip + 1]

            if List.contains op [ 0; 2; 5; 6; 7 ] && v = 7 then
                failwith "Invalid combo"

            let combo =
                if v < 4 then uint64 v
                elif v = 4 then a
                elif v = 5 then b
                elif v = 6 then c
                else 0UL

            let divided = if combo >= 64UL then 0UL else a >>> int combo
            let mutable next = ip + 2

            match op with
            | 0 -> a <- divided
            | 1 -> b <- b ^^^ uint64 v
            | 2 -> b <- combo % 8UL
            | 3 ->
                if a <> 0UL then
                    next <- v
            | 4 -> b <- b ^^^ c
            | 5 -> output.Add(int (combo % 8UL))
            | 6 -> b <- divided
            | 7 -> c <- divided
            | _ -> failwith "Invalid opcode"

            ip <- next

            if output.Count > cap then
                valid <- false

    if valid then Some(output.ToArray()) else None

let loopShift (p: int array) =
    if p.Length < 2 || p.[p.Length - 2 ..] <> [| 3; 0 |] then
        0
    else
        let mutable b = false
        let mutable c = false
        let mutable valid = true
        let mutable shift = 0
        let mutable outputs = 0
        let mutable shifts = 0

        for i in 0..2 .. p.Length - 3 do
            let op, v = p.[i], p.[i + 1]

            if
                op = 3
                || (List.contains op [ 0; 2; 5; 6; 7 ] && ((v = 5 && not b) || (v = 6 && not c)))
                || (op = 1 && not b)
                || (op = 4 && not (b && c))
            then
                valid <- false

            if op = 0 then
                if v < 1 || v > 3 then
                    valid <- false

                shift <- v
                shifts <- shifts + 1

            if List.contains op [ 1; 2; 4; 6 ] then
                b <- true

            if op = 7 then
                c <- true

            if op = 5 then
                outputs <- outputs + 1

        if valid && shifts = 1 && outputs = 1 then shift else 0

let quine (p: int array) b c =
    let shift = loopShift p
    let mutable answer = 1UL

    if shift > 0 then
        let mutable candidates = [ 0UL ]
        // A loses shift bits and B/C are overwritten before reads, so upper chunks reproduce suffixes.
        for i in p.Length - 1 .. -1 .. 0 do
            candidates <-
                [ for high in candidates do
                      for low in 0UL .. (1UL <<< shift) - 1UL do
                          if high <= (UInt64.MaxValue >>> shift) then
                              let a = (high <<< shift) ||| low

                              if run p a b c (p.Length - i) = Some p.[i..] then
                                  yield a ]

            if candidates.IsEmpty then
                failwith "No quine within uint64"

        answer <- List.min candidates
    else
        // shortcut: unusual loops use exhaustive search, add symbolic execution if needed for speed.
        while run p answer b c p.Length <> Some p do
            answer <- Checked.(+) answer 1UL

    assert (run p answer b c p.Length = Some p)
    answer

let solve (text: string) part =
    let m =
        Regex.Match(
            text,
            @"\ARegister A: (\d+)\s+Register B: (\d+)\s+Register C: (\d+)\s+Program: ([0-7](?:,[0-7])*)\s*\z"
        )

    if not m.Success then
        failwith "Invalid VM input"

    let a, b, c =
        UInt64.Parse m.Groups.[1].Value, UInt64.Parse m.Groups.[2].Value, UInt64.Parse m.Groups.[3].Value

    let p = m.Groups.[4].Value.Split(',') |> Array.map Int32.Parse

    if
        p.Length % 2 <> 0
        || ([ 0..2 .. p.Length - 1 ]
            |> List.exists (fun i -> List.contains p.[i] [ 0; 2; 5; 6; 7 ] && p.[i + 1] = 7))
    then
        failwith "Invalid instruction"

    if part = 2 then
        quine p b c |> string
    else
        match run p a b c Int32.MaxValue with
        | Some output -> output |> Array.map string |> String.concat ","
        | None -> failwith "Non-terminating program"
