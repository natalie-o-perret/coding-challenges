module Day11

open System.Numerics
open System.Text.RegularExpressions
open System.Collections.Generic

let solve (input: string) part =
    let monkeys =
        input.Replace("\r", "").Trim().Split("\n\n")
        |> Array.map (fun block ->
            let l = block.Split('\n')

            let numbers s =
                Regex.Matches(s, @"\d+") |> Seq.map (fun m -> BigInteger.Parse m.Value)

            let op = l[2].Trim().Split(' ')

            Queue<bigint>(numbers l[1]),
            op[op.Length - 2],
            (if Array.last op = "old" then
                 None
             else
                 Some(BigInteger.Parse(Array.last op))),
            Seq.head (numbers l[3]),
            int (Seq.head (numbers l[4])),
            int (Seq.head (numbers l[5])))

    let modulus =
        monkeys
        |> Array.fold (fun a (_, _, _, d, _, _) -> a / BigInteger.GreatestCommonDivisor(a, d) * d) 1I

    let counts = Array.create monkeys.Length 0I

    for _ in 1 .. (if part = 1 then 20 else 10000) do
        for i in 0 .. monkeys.Length - 1 do
            let q, op, rhs, d, yes, no = monkeys[i]

            while q.Count > 0 do
                let old = q.Dequeue()
                let b = Option.defaultValue old rhs

                let value =
                    match op with
                    | "+" -> old + b
                    | "*" -> old * b
                    | _ -> failwith "Invalid operation"

                let value = if part = 1 then value / 3I else value % modulus
                let target, _, _, _, _, _ = monkeys[if value % d = 0I then yes else no]
                target.Enqueue value
                counts[i] <- counts[i] + 1I

    counts |> Array.sortDescending |> Array.take 2 |> Array.reduce (*)
