module Solver

open System
open System.Collections.Generic

let solve (text: string) part =
    let graph = Dictionary<string, HashSet<string>>()

    for line in text.Trim().Replace("\r", "").Split('\n') do
        let edge = line.Split('-')

        if edge.Length <> 2 || edge.[0] = "" || edge.[1] = "" || edge.[0] = edge.[1] then
            failwith "Invalid edge"

        for a, b in [ edge.[0], edge.[1]; edge.[1], edge.[0] ] do
            if not (graph.ContainsKey a) then
                graph.[a] <- HashSet<string>()

            graph.[a].Add b |> ignore

    let nodes = graph.Keys |> Seq.sort |> Seq.toList

    if part = 1 then
        [ for a in nodes do
              for b in nodes do
                  if a < b && graph.[a].Contains b then
                      for c in nodes do
                          if
                              b < c
                              && graph.[a].Contains c
                              && graph.[b].Contains c
                              && ([ a; b; c ] |> List.exists (fun x -> x.StartsWith("t")))
                          then
                              yield 1 ]
        |> List.sum
        |> string
    else
        let mutable best = []

        let rec search clique candidates =
            if
                List.length clique > List.length best
                || (List.length clique = List.length best && clique < best)
            then
                best <- clique

            let rec visit =
                function
                | [] -> ()
                | v :: rest as remaining ->
                    if List.length clique + List.length remaining >= List.length best then
                        search (clique @ [ v ]) (rest |> List.filter graph.[v].Contains)
                        visit rest

            visit candidates

        search [] nodes
        String.concat "," best
