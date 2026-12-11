open System
open System.IO

let parse (text: string) =
    let text = text.Trim()

    if text.Length = 0 || text |> Seq.exists (fun c -> c < '0' || c > '9') then
        failwith "Expected one positive integer"

    match Int64.TryParse text with
    | true, value when value > 0L -> value
    | _ -> failwith "Expected one positive integer"

let sieve limit factor cap =
    let houses = Array.zeroCreate<int64> (limit + 1)

    for elf in 1..limit do
        let last =
            if cap = 0 then
                limit
            else
                int (min (int64 limit) (int64 elf * int64 cap))

        for house in elf..elf..last do
            houses[house] <- Checked.(+) houses[house] (Checked.(*) factor (int64 elf))

    houses

let solve target factor cap =
    if target <= 0L then
        failwith "Target must be positive"
    // The house's own elf guarantees a result within this bound.
    let bound = (target - 1L) / factor + 1L

    if bound >= int64 Int32.MaxValue then
        failwith "Sieve exceeds array capacity"

    sieve (int bound) factor cap
    |> Array.findIndex (fun presents -> presents >= target)

assert (solve 150L 10L 0 = 8)
assert (solve 150L 11L 50 = 8)

for factor, cap in [ 10L, 0; 11L, 50 ] do
    let houses = sieve 100 factor cap

    for house in 1..100 do
        let expected =
            [ 1..house ]
            |> List.filter (fun elf -> house % elf = 0 && (cap = 0 || house / elf <= cap))
            |> List.sumBy (fun elf -> int64 elf * factor)

        assert (houses[house] = expected)

    for target in [ 1L; factor; factor + 1L; 149L; 150L; 151L; 910L; 1001L ] do
        assert (solve target factor cap = Array.findIndex ((<=) target) houses)

assert ((sieve 51 11L 50)[51] = 781L)
assert ((sieve 50 11L 50)[50] = 1023L)
assert ((sieve 36 10L 0)[36] = 910L)

for invalid in [ ""; "0"; "-1"; "+1"; "1 2"; "1.5" ] do
    let rejected =
        try
            parse invalid |> ignore
            false
        with _ ->
            true

    assert rejected

printfn "F#: %d" (solve (parse (File.ReadAllText "../input.txt")) 11L 50)
