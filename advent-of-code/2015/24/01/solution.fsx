open System
open System.IO
open System.Numerics
open System.Collections.Generic

let solve (input: bigint array) (groups: int) =
    if input.Length = 0 || Array.exists (fun w -> w <= 0I) input then
        invalidArg "input" "Package weights must be positive"

    let weights = Array.sortDescending input
    let total = Array.sum weights

    if total % bigint groups <> 0I then
        invalidArg "input" "Total weight must be divisible by the group count"

    let target = total / bigint groups
    let used = Array.create weights.Length false
    let memo = Dictionary<bool list, bool>()

    let rec partition left =
        if left = 1 then
            true
        else
            let key = Array.toList used

            match memo.TryGetValue key with
            | true, value -> value
            | _ ->
                let first = Array.findIndex not used
                used[first] <- true

                let rec fill start need =
                    if need = 0I then
                        partition (left - 1)
                    elif
                        Array.indexed weights
                        |> Array.sumBy (fun (i, w) -> if i >= start && not used[i] then w else 0I) < need
                    then
                        false
                    else
                        let mutable possible = false
                        let mutable previous = 0I

                        for i in start .. weights.Length - 1 do
                            let w = weights[i]

                            if not possible && not used[i] && w <= need && w <> previous then
                                previous <- w
                                used[i] <- true
                                possible <- fill (i + 1) (need - w)
                                used[i] <- false

                        possible

                let possible =
                    weights[first] <= target && fill (first + 1) (target - weights[first])

                used[first] <- false
                memo[key] <- possible
                possible

    let mutable answer = None
    let mutable size = 1

    while answer.IsNone && size <= weights.Length do
        let mutable best: bigint option = None

        let rec choose start count need product =
            if count = 0 then
                if need = 0I && partition (groups - 1) then
                    best <-
                        Some(
                            match best with
                            | Some value -> min value product
                            | None -> product
                        )
            elif
                weights.Length - start >= count
                && Array.sum weights[start .. start + count - 1] >= need
                && Array.sum weights[weights.Length - count ..] <= need
                && (match best with
                    | Some value -> product < value
                    | None -> true)
            then
                let mutable previous = 0I

                for i in start .. weights.Length - count do
                    let w = weights[i]

                    if w <= need && w <> previous then
                        previous <- w
                        used[i] <- true
                        choose (i + 1) (count - 1) (need - w) (product * w)
                        used[i] <- false

        choose 0 size target 1I
        answer <- best
        size <- size + 1

    match answer with
    | Some value -> value
    | None -> invalidArg "input" "Packages cannot be partitioned into equal-weight groups"

let sample = [| 1I; 2I; 3I; 4I; 5I; 7I; 8I; 9I; 10I; 11I |]
assert (solve sample 3 = 99I)
assert (solve sample 4 = 44I)
assert (solve [| 1I; 2I; 3I; 4I; 5I; 9I; 10I; 12I; 14I |] 3 = 90I)
assert (solve [| 1I; 1I; 1I; 1I; 2I; 2I; 2I; 2I |] 3 = 4I)
assert (solve [| 1I; 1I; 1I; 1I; 2I; 2I; 2I; 2I |] 4 = 2I)
assert (solve (Array.create 36 1I) 3 = 1I)
assert (solve (Array.create 6 1000000000000I) 3 = 1000000000000000000000000I)

for invalid in
    [ [||]
      [| 0I; 1I; 2I |]
      [| -1I; 2I; 2I |]
      [| 1I; 2I; 4I |]
      [| 1I; 2I; 3I; 6I |] ] do
    let rejected =
        try
            solve invalid 3 |> ignore
            false
        with :? ArgumentException ->
            true

    assert rejected

let input =
    File.ReadAllText("../input.txt").Split((null: char array), StringSplitOptions.RemoveEmptyEntries)
    |> Array.map BigInteger.Parse

printfn "F#: %O" (solve input 3)
