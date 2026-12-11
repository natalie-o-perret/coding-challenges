module Assembunny

open System
open System.Collections.Generic
open System.Globalization

type private Instruction = { Op: string; X: string; Y: string }

let private register (x: string) =
    if x.Length = 1 && x[0] >= 'a' && x[0] <= 'd' then
        int x[0] - int 'a'
    else
        -1

let private parse (text: string) =
    let code =
        [| for line in text.Split('\n') do
               let words = line.Split((null: char array), StringSplitOptions.RemoveEmptyEntries)

               if words.Length > 0 then
                   let count =
                       match words[0] with
                       | "cpy"
                       | "jnz" -> 3
                       | "inc"
                       | "dec"
                       | "tgl"
                       | "out" -> 2
                       | _ -> failwithf "Unknown instruction: %s" line

                   if words.Length <> count then
                       failwithf "Invalid instruction: %s" line

                   for word in words[1..] do
                       if register word < 0 then
                           Int64.Parse(word, CultureInfo.InvariantCulture) |> ignore

                   yield
                       { Op = words[0]
                         X = words[1]
                         Y = if count = 3 then words[2] else "" } |]

    if code.Length = 0 then
        failwith "Empty program"

    code

let private execute text initialA initialC clock optimise =
    let code = parse text
    let registers = [| initialA; 0L; initialC; 0L |]

    let value x =
        let r = register x in

        if r >= 0 then
            registers[r]
        else
            Int64.Parse(x, CultureInfo.InvariantCulture)

    let signature () =
        code |> Array.map (fun i -> i.Op + " " + i.X + " " + i.Y) |> String.concat ";"

    let mutable version = signature ()
    let mutable ip = 0L
    let mutable emitted = 0L
    let mutable expected = 0
    let mutable result = None

    let seen =
        Dictionary<struct (int64 * int64 * int64 * int64 * int64 * int * string), int64>()

    while ip >= 0L && ip < int64 code.Length && Option.isNone result do
        if clock then
            let state =
                struct (ip, registers[0], registers[1], registers[2], registers[3], expected, version)

            match seen.TryGetValue state with
            | true, previous -> result <- Some(emitted > previous)
            | _ -> seen.Add(state, emitted)

        if Option.isNone result then
            let pc = int ip
            let mutable skip = 0

            if optimise && pc + 5 < code.Length then
                let p, q, r, s, t, u =
                    code[pc], code[pc + 1], code[pc + 2], code[pc + 3], code[pc + 4], code[pc + 5]

                let a, b, d = register q.X, register r.X, register t.X

                if
                    p.Op = "cpy"
                    && q.Op = "inc"
                    && r.Op = "dec"
                    && t.Op = "dec"
                    && s = { Op = "jnz"; X = r.X; Y = "-2" }
                    && u = { Op = "jnz"; X = t.X; Y = "-5" }
                    && p.Y = r.X
                    && a >= 0
                    && b >= 0
                    && d >= 0
                    && a <> b
                    && b <> d
                    && a <> d
                    && p.X <> q.X
                    && p.X <> r.X
                    && p.X <> t.X
                    && value p.X > 0L
                    && registers[d] > 0L
                then
                    // The current code must still be a terminating loop with independent counters.
                    registers[a] <- Checked.(+) registers[a] (Checked.(*) (value p.X) registers[d])
                    registers[b] <- 0L
                    registers[d] <- 0L
                    skip <- 6

            if optimise && skip = 0 && pc + 2 < code.Length then
                let p, q, r = code[pc], code[pc + 1], code[pc + 2]
                let a, b = register p.X, register q.X

                if
                    p.Op = "inc"
                    && q.Op = "dec"
                    && r = { Op = "jnz"; X = q.X; Y = "-2" }
                    && a >= 0
                    && b >= 0
                    && a <> b
                    && registers[b] > 0L
                then
                    registers[a] <- Checked.(+) registers[a] registers[b]
                    registers[b] <- 0L
                    skip <- 3

            if skip > 0 then
                ip <- Checked.(+) ip (int64 skip)
            else
                let instruction = code[pc]
                let source, destination = register instruction.X, register instruction.Y
                let mutable jump = 1L

                match instruction.Op with
                | "cpy" when destination >= 0 -> registers[destination] <- value instruction.X
                | "inc" when source >= 0 -> registers[source] <- Checked.(+) registers[source] 1L
                | "dec" when source >= 0 -> registers[source] <- Checked.(-) registers[source] 1L
                | "jnz" when value instruction.X <> 0L -> jump <- value instruction.Y
                | "tgl" ->
                    let delta = value instruction.X

                    if delta >= -ip && delta < int64 code.Length - ip then
                        let target = Checked.(+) ip delta
                        let old = code[int target]

                        let op =
                            if old.Y = "" then
                                (if old.Op = "inc" then "dec" else "inc")
                            else
                                (if old.Op = "jnz" then "cpy" else "jnz")

                        code[int target] <- { old with Op = op }
                        version <- signature ()
                | "out" when clock ->
                    if value instruction.X <> int64 expected then
                        result <- Some false
                    else
                        expected <- 1 - expected
                        emitted <- Checked.(+) emitted 1L
                | _ -> ()

                if jump < -ip || jump >= int64 code.Length - ip then
                    result <- Some false
                else
                    ip <- Checked.(+) ip jump

    registers[0], Option.defaultValue false result

let run text initialA initialC =
    execute text initialA initialC false true |> fst

let solve text initialC = run text 0L initialC
let isClock text seed = execute text seed 0L true true |> snd

let clockSeed text =
    let mutable seed = 1L

    while not (isClock text seed) do
        seed <- Checked.(+) seed 1L

    seed

let selfTest () =
    assert (solve "cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a" 0L = 42L)
    assert (run "cpy 2 a\ntgl a\ntgl a\ntgl a\ncpy 1 a\ndec a\ndec a" 0L 0L = 3L)
    assert (run "cpy 1 2\ninc 2\ninc a" 0L 0L = 1L)
    assert (run "inc a\ntgl 9223372036854775807\ninc a\njnz 1 9223372036854775807" 0L 0L = 2L)

    for code in
        [ "cpy 3 b\ncpy 2 d\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5"
          "cpy 2 b\ncpy 2 d\ncpy b c\ninc b\ndec c\njnz c -2\ndec d\njnz d -5\ncpy b a"
          "cpy 3 b\ncpy 2 d\ntgl 2\ncpy b c\ninc a\ndec c\njnz c -2\ndec d\njnz d -5" ] do
        assert (fst (execute code 0L 0L false true) = fst (execute code 0L 0L false false))

    assert (isClock "out 0\nout 1\njnz 1 -2" 1L)
    assert (not (isClock "out 0\nout 1" 1L))
    assert (not (isClock "out 0\nout 1\ntgl -2\njnz 1 -3" 1L))
    assert (not (isClock "jnz 1 0" 1L))
    assert (not (isClock "cpy 100 b\nout 0\nout 1\ndec b\njnz b -3\nout 0\nout 0" 1L))
    assert (clockSeed "dec a\nout a\ninc a\nout a\njnz 1 -4" = 1L)
    assert (clockSeed "out 0\nout 1\njnz 1 -2" = 1L)
