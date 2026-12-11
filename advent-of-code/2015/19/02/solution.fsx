open System
open System.IO
open System.Text.RegularExpressions
open System.Collections.Generic

let atoms text =
    let tokens =
        Regex.Matches(text, "[A-Z][a-z]?|e")
        |> Seq.map (fun m -> m.Value)
        |> Seq.toArray

    if tokens.Length = 0 || String.concat "" tokens <> text then
        failwith "Invalid molecule"

    tokens

let parse (text: string) =
    let sections = text.Trim().Replace("\r\n", "\n").Split("\n\n")

    if sections.Length <> 2 || not (Regex.IsMatch(sections[1], "\\A[A-Za-z0-9]+\\z")) then
        failwith "Expected rules, a blank line, and one molecule"

    let rules =
        sections[0].Split '\n'
        |> Array.map (fun line ->
            let sides = line.Split " => "

            if
                sides.Length <> 2
                || sides |> Array.exists (fun s -> not (Regex.IsMatch(s, "\\A[A-Za-z0-9]+\\z")))
            then
                failwith "Invalid replacement rule"

            sides[0], sides[1])

    rules, sections[1]

let replacements (word: string array) (left: string array) (right: string array) =
    seq {
        for i in 0 .. word.Length - left.Length do
            if word[i .. i + left.Length - 1] = left then
                yield Array.concat [ word[.. i - 1]; right; word[i + left.Length ..] ]
    }

let key = String.concat " "

let reverseSearch (rules: (string * string) array) (target: string) =
    if rules |> Array.exists (fun (left, right) -> right.Length < left.Length) then
        failwith "Raw-string search requires nonshrinking rules"

    let shrink =
        max
            1
            (rules
             |> Array.map (fun (left, right) -> right.Length - left.Length)
             |> Array.max)

    let heuristic (word: string) = (word.Length - 1 + shrink - 1) / shrink
    let queue = PriorityQueue<string * int, int>()
    let best = Dictionary<string, int>()
    best[target] <- 0
    queue.Enqueue((target, 0), heuristic target)
    let mutable answer = None

    while queue.Count > 0 && answer.IsNone do
        let word, cost = queue.Dequeue()

        if best[word] = cost then
            if word = "e" then
                answer <- Some cost
            else
                for left, right in rules do
                    for i in 0 .. word.Length - right.Length do
                        if word.Substring(i, right.Length) = right then
                            let next = word.Substring(0, i) + left + word.Substring(i + right.Length)

                            match best.TryGetValue next with
                            | true, old when old <= cost + 1 -> ()
                            | _ ->
                                best[next] <- cost + 1
                                queue.Enqueue((next, cost + 1), cost + 1 + heuristic next)

    answer

let relax (costs: Dictionary<int, int>) symbol cost =
    match costs.TryGetValue symbol with
    | true, old when old <= cost -> ()
    | _ -> costs[symbol] <- cost

let chartMinimum (rules: (string array * string array) array) (target: string array) =
    let ids = Dictionary<string, int>()

    for symbol in Array.concat [ [| "e" |]; target; rules |> Array.collect (fun (a, b) -> Array.append a b) ] do
        if not (ids.ContainsKey symbol) then
            ids[symbol] <- ids.Count

    let mutable size = ids.Count
    let units = Dictionary<int, ResizeArray<int>>()
    let binary = Dictionary<int, ResizeArray<int * int * int>>()

    let addBinary child parent sibling weight =
        if not (binary.ContainsKey child) then
            binary[child] <- ResizeArray()

        binary[child].Add(parent, sibling, weight)

    for left, right in rules do
        let mutable parent = ids[left[0]]
        let children = right |> Array.map (fun s -> ids[s])

        if children.Length = 1 then
            if not (units.ContainsKey children[0]) then
                units[children[0]] <- ResizeArray()

            units[children[0]].Add parent
        else
            for i in 0 .. children.Length - 3 do
                addBinary children[i] parent size (if i = 0 then 1 else 0)
                parent <- size
                size <- size + 1

            addBinary
                children[children.Length - 2]
                parent
                children[children.Length - 1]
                (if children.Length = 2 then 1 else 0)
    // Unit closure handles cycles. Only one binarised edge costs a rewrite.
    let ancestors =
        Array.init size (fun child ->
            let costs = Dictionary<int, int>()
            let queue = Queue<int>()
            costs[child] <- 0
            queue.Enqueue child

            while queue.Count > 0 do
                let current = queue.Dequeue()

                match units.TryGetValue current with
                | true, parents ->
                    for parent in parents do
                        if costs.TryAdd(parent, costs[current] + 1) then
                            queue.Enqueue parent
                | _ -> ()

            costs)

    let n = target.Length
    let chart = Array2D.zeroCreate<Dictionary<int, int>> n (n + 1)

    for length in 1..n do
        for start in 0 .. n - length do
            let finish = start + length
            let cell = Dictionary<int, int>()

            if length = 1 then
                cell[ids[target[start]]] <- 0

            for split in start + 1 .. finish - 1 do
                for KeyValue(child, cost) in chart[start, split] do
                    match binary.TryGetValue child with
                    | true, productions ->
                        for parent, sibling, weight in productions do
                            match chart[split, finish].TryGetValue sibling with
                            | true, other -> relax cell parent (cost + other + weight)
                            | _ -> ()
                    | _ -> ()

            for KeyValue(child, cost) in cell |> Seq.toArray do
                for KeyValue(parent, weight) in ancestors[child] do
                    relax cell parent (cost + weight)

            chart[start, finish] <- cell

    match chart[0, n].TryGetValue ids["e"] with
    | true, answer -> Some answer
    | _ -> None

let solve text =
    let rules, target = parse text

    let tokenised =
        try
            Some(rules |> Array.map (fun (a, b) -> atoms a, atoms b), atoms target)
        with _ ->
            None

    let answer =
        match tokenised with
        | Some(tokenRules, tokenTarget) ->
            let symbols =
                Array.append tokenTarget (tokenRules |> Array.collect snd) |> Array.distinct

            // A two-letter LHS can also straddle X + e.
            let crosses =
                rules
                |> Array.exists (fun (left, _) ->
                    left.Length = 2
                    && left.EndsWith('e')
                    && Array.contains (left.Substring(0, 1)) symbols
                    && Array.contains "e" symbols)

            let safe =
                not crosses
                && tokenRules |> Array.forall (fun (a, _) -> a.Length = 1)
                && rules
                   |> Array.forall (fun (left, _) ->
                       symbols
                       |> Array.forall (fun atom -> not (atom.Contains(left, StringComparison.Ordinal)) || atom = left))

            if safe then
                chartMinimum tokenRules tokenTarget
            else
                reverseSearch rules target
        | None -> reverseSearch rules target

    answer
    |> Option.defaultWith (fun () -> failwith "Molecule cannot be derived from e")

let sample = "H => HO\nH => OH\nO => HH\ne => H\ne => O\n\n"
assert (solve (sample + "HOH") = 3)
assert (solve (sample + "HOHOHO") = 6)
assert (solve "e => AB\nAB => ABA\n\nABA" = 2)
assert (solve "e => ABCD\n\nABCD" = 1)
assert (solve "e => He\nH => HO\n\nHOe" = 2)
assert (solve "e => H2O\nH => OO\n\nOO2O" = 2)
assert (solve "e => BH\nB => H\nH => e\nHe => ZZ\n\nZZ" = 4)

let choices =
    [| "e", "A"; "e", "B"; "A", "AA"; "A", "B"; "B", "AB"; "B", "A" |]
    |> Array.map (fun (a, b) -> atoms a, atoms b)
// Every subset, including unit cycles and unreachable words, checked against BFS.
for mask in 0..63 do
    let rules =
        choices
        |> Array.mapi (fun i r -> i, r)
        |> Array.choose (fun (i, r) -> if mask &&& (1 <<< i) <> 0 then Some r else None)

    let distances = Dictionary<string, int>()
    let queue = Queue<string array>()
    distances["e"] <- 0
    queue.Enqueue [| "e" |]

    while queue.Count > 0 do
        let word = queue.Dequeue()

        for left, right in rules do
            for next in replacements word left right do
                if next.Length <= 3 && distances.TryAdd(key next, distances[key word] + 1) then
                    queue.Enqueue next

    for length in 1..3 do
        for bits in 0 .. (1 <<< length) - 1 do
            let word = Array.init length (fun i -> if bits &&& (1 <<< i) = 0 then "A" else "B")

            let expected =
                match distances.TryGetValue(key word) with
                | true, n -> Some n
                | _ -> None

            assert (chartMinimum rules word = expected)

printfn "F#: %d" (solve (File.ReadAllText "../input.txt"))
