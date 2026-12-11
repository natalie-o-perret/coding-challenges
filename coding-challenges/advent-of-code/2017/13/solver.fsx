module Solver

open System.Numerics

let caught (delay: int64) (depth: int64) period =
    (uint64 (delay % period) + uint64 (depth % period)) % uint64 period = 0UL

let solve (source: string) part =
    let layers =
        source.Trim().Split('\n')
        |> Array.map (fun line ->
            let fields = line.Trim().Split(": ")

            if fields.Length <> 2 then
                failwith "invalid layer"

            let depth, size = int64 fields[0], int64 fields[1]

            if depth < 0L || size < 1L then
                failwith "invalid layer"

            depth, Checked.(*) 2L (size - 1L), size)

    if part = 1 then
        layers
        |> Array.sumBy (fun (d, p, r) -> if p = 0L || d % p = 0L then Checked.(*) d r else 0L)
    elif layers |> Array.exists (fun (_, p, _) -> p = 0L) then
        -1L
    else
        let period =
            layers
            |> Array.fold
                (fun (a: bigint) (_, p, _) -> let b = bigint p in a / BigInteger.GreatestCommonDivisor(a, b) * b)
                1I

        let mutable delay = 0L

        while bigint delay < period
              && (layers |> Array.exists (fun (d, p, _) -> caught delay d p)) do
            delay <- Checked.(+) delay 1L

        if bigint delay = period then -1L else delay
