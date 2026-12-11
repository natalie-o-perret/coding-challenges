module Solver

open System.Collections.Generic

let solve (source: string) part =
    let graph = Dictionary<int, HashSet<int>>()

    let add a b =
        if a < 0 || b < 0 then
            failwith "negative node"

        if not (graph.ContainsKey a) then
            graph[a] <- HashSet()

        graph[a].Add b |> ignore

    for line in source.Trim().Split('\n') do
        let fields = line.Trim().Split(" <-> ")

        if fields.Length <> 2 then
            failwith "invalid edge"

        let a = int fields[0]

        for b in fields[1].Split(", ") |> Array.map int do
            add a b
            add b a

    if not (graph.ContainsKey 0) then
        failwith "missing zero"

    let unseen = HashSet(graph.Keys)
    let mutable groups, zero = 0, 0

    while unseen.Count > 0 do
        let seen = HashSet<int>()
        let pending = Stack<int>()
        pending.Push(Seq.head unseen)

        while pending.Count > 0 do
            let node = pending.Pop()

            if seen.Add node then
                for neighbour in graph[node] do
                    pending.Push neighbour

        if seen.Contains 0 then
            zero <- seen.Count

        unseen.ExceptWith seen
        groups <- groups + 1

    if part = 1 then zero else groups
