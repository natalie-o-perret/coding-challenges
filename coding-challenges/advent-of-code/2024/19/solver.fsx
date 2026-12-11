module Solver

open System

let solve (text: string) part =
    let blocks = text.Trim().Replace("\r", "").Split("\n\n")
    let towels = blocks.[0].Split(", ")

    if towels |> Array.exists String.IsNullOrEmpty then
        failwith "Empty towel"

    blocks.[1].Split('\n')
    |> Array.sumBy (fun design ->
        let dp = Array.zeroCreate<int64> (design.Length + 1)
        dp.[0] <- 1L

        for i in 1 .. design.Length do
            for t in towels do
                if i >= t.Length && design.Substring(i - t.Length, t.Length) = t then
                    dp.[i] <- Checked.(+) dp.[i] dp.[i - t.Length]

        if part = 1 then
            (if dp.[design.Length] > 0L then 1L else 0L)
        else
            dp.[design.Length])
