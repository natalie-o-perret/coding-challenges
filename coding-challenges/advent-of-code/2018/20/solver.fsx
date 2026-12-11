module Solver

open System.Collections.Generic

let solve threshold (source: string) =
    let text = source.Trim()

    if text.Length < 2 || text.[0] <> '^' || text.[text.Length - 1] <> '$' then
        failwith "Missing anchors"

    let graph = Dictionary<int * int, HashSet<int * int>>()

    let edge a b =
        if not (graph.ContainsKey a) then
            graph.[a] <- HashSet<_>()

        graph.[a].Add b |> ignore

    let mutable current = Set.singleton (0, 0)
    let stack = Stack<Set<int * int> * Set<int * int>>()

    for c in text.[1 .. text.Length - 2] do
        match c with
        | 'N'
        | 'E'
        | 'S'
        | 'W' ->
            let dx, dy =
                match c with
                | 'N' -> 0, -1
                | 'S' -> 0, 1
                | 'E' -> 1, 0
                | _ -> -1, 0

            current <-
                current
                |> Set.map (fun (x, y) ->
                    let q = x + dx, y + dy in
                    edge (x, y) q
                    edge q (x, y)
                    q)
        | '(' -> stack.Push((current, Set.empty))
        | '|' when stack.Count > 0 ->
            let start, ends = stack.Pop()
            stack.Push((start, Set.union ends current))
            current <- start
        | ')' when stack.Count > 0 ->
            let _, ends = stack.Pop()
            current <- Set.union ends current
        | _ -> failwith "Invalid expression"

    if stack.Count <> 0 then
        failwith "Unclosed group"

    let distances = Dictionary<int * int, int>()
    let queue = Queue<int * int>()
    distances.[(0, 0)] <- 0
    queue.Enqueue((0, 0))

    while queue.Count > 0 do
        let p = queue.Dequeue()

        if graph.ContainsKey p then
            for q in graph.[p] do
                if not (distances.ContainsKey q) then
                    distances.[q] <- distances.[p] + 1
                    queue.Enqueue q

    Seq.max distances.Values, (distances.Values |> Seq.filter (fun d -> d >= threshold) |> Seq.length)

let check () =
    assert (solve 1000 "^(E|NNNN)SSSS$" = (5, 0))
    assert (solve 1000 ("^" + System.String('E', 1001) + "$") = (1001, 2))
    assert (solve 1000 "^WNE$" = (3, 0))
    assert (fst (solve 1000 "^ENWWW(NEEE|SSE(EE|N))$") = 10)
    assert (solve 2 "^N(E|W)N$" = (3, 4))
    assert (fst (solve 1000 "^N(E|)N$") = 3)
