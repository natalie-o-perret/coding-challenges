open System
open System.Text.RegularExpressions

let solve (source: string) workers (duration: bigint) =
    if workers < 1 || duration < 0I then
        invalidArg "workers" "Invalid worker configuration"

    let edges = Collections.Generic.SortedDictionary<char, Set<char>>()
    use reader = new IO.StringReader(source)
    let mutable line = reader.ReadLine()

    while not (isNull line) do
        let m =
            Regex.Match(line, @"^Step ([A-Z]) must be finished before step ([A-Z]) can begin\.$")

        if not m.Success then
            failwith "Invalid dependency"

        let a, b = m.Groups.[1].Value.[0], m.Groups.[2].Value.[0]

        if not (edges.ContainsKey a) then
            edges.[a] <- Set.empty

        if not (edges.ContainsKey b) then
            edges.[b] <- Set.empty

        edges.[b] <- Set.add a edges.[b]
        line <- reader.ReadLine()

    let mutable doneSteps = Set.empty
    let mutable active = Map.empty
    let mutable order = ""
    let mutable time = 0I

    while doneSteps.Count < edges.Count do
        for KeyValue(n, deps) in edges do
            if
                active.Count < workers
                && not (Set.contains n doneSteps)
                && not (Map.containsKey n active)
                && Set.isSubset deps doneSteps
            then
                active <- Map.add n (time + duration + bigint (int n - int 'A' + 1)) active

        if Map.isEmpty active then
            failwith "Dependency cycle"

        time <- active |> Map.values |> Seq.min

        let finished =
            active |> Map.toList |> List.filter (fun (_, endTime) -> endTime = time)

        for n, _ in finished do
            active <- Map.remove n active
            doneSteps <- Set.add n doneSteps
            order <- order + string n

    order, time

let checks () =
    let sample =
        [ "CA"; "CF"; "AB"; "AD"; "BE"; "DE"; "FE" ]
        |> List.map (fun s -> $"Step {s.[0]} must be finished before step {s.[1]} can begin.")
        |> String.concat "\n"

    assert (fst (solve sample 1 0I) = "CABDFE")
    assert (snd (solve sample 2 0I) = 15I)

    let simultaneous =
        "Step A must be finished before step D can begin.\nStep B must be finished before step C can begin.\nStep D must be finished before step E can begin.\nStep C must be finished before step E can begin."

    assert (snd (solve simultaneous 2 0I) = 10I)

    let rejected =
        try
            solve "Step A must be finished before step A can begin." 1 0I |> ignore
            false
        with _ ->
            true

    assert rejected
