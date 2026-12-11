module CrossedWires

open System
open System.Collections.Generic
open System.Numerics

type Gate =
    { A: string
      Op: string
      B: string
      Out: string }

let parse (source: string) =
    let sections = source.Replace("\r", "").Trim().Split("\n\n")

    if sections.Length <> 2 then
        failwith "expected inputs and gates"

    let values = Dictionary<string, int>()

    for line in sections[0].Split('\n') do
        let fields = line.Split(": ")

        if fields.Length <> 2 || (fields[1] <> "0" && fields[1] <> "1") then
            failwith "invalid bit"

        values.Add(fields[0], int fields[1])

    let names = HashSet<string>(values.Keys)

    let gates =
        sections[1].Split('\n')
        |> Array.map (fun line ->
            let f = line.Split(' ', StringSplitOptions.RemoveEmptyEntries)

            if f.Length <> 5 || f[3] <> "->" || not (List.contains f[1] [ "AND"; "OR"; "XOR" ]) then
                failwith "invalid gate"

            if not (names.Add f[4]) then
                failwith "duplicate output"

            { A = f[0]
              Op = f[1]
              B = f[2]
              Out = f[4] })

    if gates |> Array.exists (fun g -> not (names.Contains g.A && names.Contains g.B)) then
        failwith "undefined wire"

    values, gates

let evaluate (initial: Dictionary<string, int>) (gates: Gate array) =
    let values = Dictionary<string, int>(initial)
    let mutable pending = Array.toList gates

    while not pending.IsEmpty do
        let mutable rest = []

        for g in pending do
            if values.ContainsKey g.A && values.ContainsKey g.B then
                let a, b = values[g.A], values[g.B]

                values[g.Out] <-
                    match g.Op with
                    | "AND" -> a &&& b
                    | "OR" -> a ||| b
                    | "XOR" -> a ^^^ b
                    | _ -> failwith "invalid gate"
            else
                rest <- g :: rest

        if rest.Length = pending.Length then
            failwith "cyclic circuit"

        pending <- List.rev rest

    let bits = HashSet<int>()
    let mutable answer = 0I

    for KeyValue(name, value) in values do
        if name.StartsWith "z" then
            let bit = int name[1..]

            if bit < 0 || not (bits.Add bit) then
                failwith "invalid output bit"

            answer <- answer ||| (bigint value <<< bit)

    if not (bits.SetEquals(seq { 0 .. bits.Count - 1 })) then
        failwith "non-contiguous output"

    answer

let repair (values: Dictionary<string, int>) (gates: Gate array) pairCount =
    let names prefix =
        values.Keys
        |> Seq.filter (fun k -> k.StartsWith(prefix: string))
        |> Seq.sort
        |> Seq.toArray

    let xs, ys = names "x", names "y"

    if xs.Length = 0 || xs.Length <> ys.Length then
        failwith "missing adder inputs"

    let wire prefix bit =
        prefix + (string bit).PadLeft(xs[0].Length - 1, '0')

    let n = xs.Length

    if xs <> Array.init n (wire "x") || ys <> Array.init n (wire "y") then
        failwith "non-contiguous inputs"

    let key op a b = if a <= b then op, a, b else op, b, a
    let index = Dictionary<string * string * string, int>()
    gates |> Array.iteri (fun i g -> index.Add(key g.Op g.A g.B, i))

    let find op a b =
        match index.TryGetValue(key op a b) with
        | true, i -> i
        | _ -> -1

    let basic = Array.init n (fun i -> find "XOR" xs[i] ys[i], find "AND" xs[i] ys[i])

    if basic |> Array.exists (fun (p, g) -> p < 0 || g < 0) then
        failwith "missing input gate"

    let original = gates |> Array.map _.Out

    if
        Set.ofList [ for i in 0..n -> wire "z" i ]
        <> (original |> Array.filter (fun w -> w.StartsWith "z") |> Set.ofArray)
    then
        failwith "invalid adder outputs"

    let seen = HashSet<string array * Set<string>>(HashIdentity.Structural)

    let rec search (outputs: string array) (used: Set<string>) (swaps: (string * string) list) =
        if not (seen.Add(outputs, used)) then
            None
        else
            let producers = outputs |> Array.mapi (fun i name -> name, i) |> Map.ofArray

            let apply requirements =
                let trial = Array.copy outputs
                let mutable touched = used
                let mutable pairs = swaps
                let mutable valid = true

                for producer, target in requirements do
                    let current = trial[producer]

                    if valid && current <> target then
                        if
                            touched.Contains current
                            || touched.Contains target
                            || not (producers.ContainsKey target)
                        then
                            valid <- false
                        else
                            let other = Array.findIndex ((=) target) trial
                            trial[producer] <- target
                            trial[other] <- current
                            touched <- touched.Add(current).Add(target)
                            pairs <- (current, target) :: pairs

                            if pairs.Length > pairCount then
                                valid <- false

                if valid && trial <> outputs then
                    search trial touched pairs
                else
                    None

            let alternatives = ResizeArray<string * int * int * bool>()

            let backtrack requirements =
                let direct =
                    if List.isEmpty requirements then
                        None
                    else
                        apply requirements

                match direct with
                | Some _ -> direct
                | None ->
                    alternatives
                    |> Seq.rev
                    |> Seq.tryPick (fun (op, a, b, paired) ->
                        gates
                        |> Seq.filter (fun g ->
                            g.Op = op
                            && producers.ContainsKey g.A
                            && producers.ContainsKey g.B
                            && (not paired || find "AND" g.A g.B >= 0))
                        |> Seq.tryPick (fun g ->
                            [ g.A, g.B; g.B, g.A ] |> List.tryPick (fun (u, v) -> apply [ a, u; b, v ])))

            let p0, carry0 = basic[0]

            if outputs[p0] <> wire "z" 0 then
                apply [ p0, wire "z" 0 ]
            else
                let rec walk bit carry =
                    if bit = n then
                        if outputs[carry] <> wire "z" n then
                            backtrack [ carry, wire "z" n ]
                        // The complete recurrence is an exact proof for every adder input.
                        elif swaps.Length = pairCount then
                            Some swaps
                        else
                            backtrack []
                    else
                        let p, g = basic[bit]
                        alternatives.Add("XOR", p, carry, true)

                        let s, h =
                            find "XOR" outputs[p] outputs[carry], find "AND" outputs[p] outputs[carry]

                        if s < 0 || h < 0 then
                            backtrack []
                        elif outputs[s] <> wire "z" bit then
                            backtrack [ s, wire "z" bit ]
                        else
                            alternatives.Add("OR", g, h, false)
                            let next = find "OR" outputs[g] outputs[h]
                            if next < 0 then backtrack [] else walk (bit + 1) next

                walk 1 carry0

    match search original Set.empty [] with
    | Some pairs -> pairs |> List.collect (fun (a, b) -> [ a; b ]) |> List.sort |> String.concat ","
    | None -> failwith "no disjoint ripple-adder repair"

let selfTest () =
    let values = Dictionary<string, int>()

    for i in 0..3 do
        values[$"x{i:D2}"] <- (5 >>> i) &&& 1
        values[$"y{i:D2}"] <- (6 >>> i) &&& 1

    let gate a op b output = { A = a; Op = op; B = b; Out = output }

    let gates =
        ResizeArray<Gate>([ gate "x00" "XOR" "y00" "z00"; gate "x00" "AND" "y00" "c01" ])

    for i in 1..3 do
        let x, y, p, g, h, c =
            $"x{i:D2}", $"y{i:D2}", $"p{i:D2}", $"g{i:D2}", $"h{i:D2}", $"c{i:D2}"

        gates.AddRange
            [ gate x "XOR" y p
              gate x "AND" y g
              gate p "XOR" c $"z{i:D2}"
              gate p "AND" c h
              gate g "OR" h (if i = 3 then "z04" else $"c{i + 1:D2}") ]

    let gs = gates.ToArray()
    assert (evaluate values gs = 11I && repair values gs 0 = "")

    let swaps =
        [ "z00", "z01"; "z02", "z03"; "p01", "g01"; "p02", "g02" ]
        |> List.collect (fun (a, b) -> [ a, b; b, a ])
        |> Map.ofList

    let broken =
        gs
        |> Array.map (fun g ->
            { g with
                Out = Map.tryFind g.Out swaps |> Option.defaultValue g.Out })

    assert (repair values broken 4 = "g01,g02,p01,p02,z00,z01,z02,z03")

    for x in 0..15 do
        for y in 0..15 do
            for i in 0..3 do
                values[$"x{i:D2}"] <- (x >>> i) &&& 1
                values[$"y{i:D2}"] <- (y >>> i) &&& 1

            assert (evaluate values gs = bigint (x + y))
