open System
open System.IO
open System.Text.RegularExpressions

let mobius number =
    let mutable n = number
    let mutable sign = 1
    let mutable prime = 2
    let mutable square = false

    while prime * prime <= n do
        if n % prime = 0 then
            n <- n / prime
            sign <- -sign

            if n % prime = 0 then
                square <- true

        prime <- prime + 1

    if square then 0
    elif n > 1 then -sign
    else sign

let invalidSum (source: string) anyRepeats =
    // shortcut: IDs have at most 18 digits, widen the bound and fixed-width peers for larger IDs.
    let ranges =
        source.Trim().Split(',')
        |> Array.map (fun item ->
            let item = item.Trim()

            if not (Regex.IsMatch(item, "^[1-9][0-9]{0,17}-[1-9][0-9]{0,17}$")) then
                failwith "Expected positive ranges of at most 18 digits, without leading zeroes"

            let ends = item.Split('-') |> Array.map Int64.Parse

            if ends[0] > ends[1] then
                failwith "Reversed range"

            ends[0], ends[1])
        |> Array.sort

    let merged = ResizeArray<int64 * int64>()

    for low, high in ranges do
        if merged.Count > 0 && low <= snd merged[merged.Count - 1] + 1L then
            let oldLow, oldHigh = merged[merged.Count - 1]
            merged[merged.Count - 1] <- oldLow, max high oldHigh
        else
            merged.Add(low, high)

    let mutable total = 0I

    for low, high in merged do
        for length in 2..18 do
            for width in 1 .. length / 2 do
                if length % width = 0 && (anyRepeats || length = 2 * width) then
                    // Mobius coefficients deduplicate IDs with several repeating periods.
                    let coefficient = if anyRepeats then -mobius(length / width) else 1
                    let factor = (pown 10L length - 1L) / (pown 10L width - 1L)
                    let first = max (pown 10L (width - 1)) ((low + factor - 1L) / factor)
                    let last = min (pown 10L width - 1L) (high / factor)

                    if first <= last then
                        total <-
                            total
                            + bigint coefficient
                              * bigint factor
                              * bigint (first + last)
                              * bigint (last - first + 1L)
                              / 2I

    total

assert (invalidSum "1-120" false = 495I)
assert (invalidSum "1-120" true = 606I)
assert (invalidSum "11-22,22-33" true = 66I)
assert (invalidSum "121212-121212" false = 0I)
assert (invalidSum "121212-121212" true = 121212I)
assert (invalidSum "111111-111111" true = 111111I)
assert (invalidSum "10000-10005" true = 0I)
assert (invalidSum "999999999999999999-999999999999999999" true = 999999999999999999I)
printfn "F#: %O" (invalidSum (File.ReadAllText "../input.txt") false)
