module Solver

open System
open System.Collections.Generic

let step n =
    let n = (n ^^^ (n <<< 6)) &&& 16777215L
    let n = (n ^^^ (n >>> 5)) &&& 16777215L
    (n ^^^ (n <<< 11)) &&& 16777215L

let solve (text: string) part =
    let totals = Dictionary<int, int64>()
    let mutable sum = 0L

    for line in text.Split((null: char array), StringSplitOptions.RemoveEmptyEntries) do
        let mutable n = Int64.Parse line

        if n < 0L then
            failwith "Negative secret"

        let mutable previous = int (n % 10L)
        let mutable key = 0
        let seen = HashSet<int>()

        for i in 1..2000 do
            n <- step n
            let price = int (n % 10L)
            key <- (key % 6859) * 19 + price - previous + 9
            previous <- price

            if i >= 4 && seen.Add key then
                totals.[key] <- (if totals.ContainsKey key then totals.[key] else 0L) + int64 price

        sum <- Checked.(+) sum n

    if part = 1 then sum else Seq.fold max 0L totals.Values
