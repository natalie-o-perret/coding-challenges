module Day20

open System.Numerics

let solve (input: string) part =
    let original =
        input.Split('\n', System.StringSplitOptions.RemoveEmptyEntries)
        |> Array.mapi (fun i s -> i, BigInteger.Parse(s) * (if part = 1 then 1I else 811589153I))

    if
        original.Length < 2
        || (original |> Array.filter (snd >> (=) 0I) |> Array.length) <> 1
    then
        failwith "Need at least two numbers and exactly one zero"

    let mixed = ResizeArray<int * bigint>(original)

    for _ in 1 .. (if part = 1 then 1 else 10) do
        for (id, value) as p in original do
            let index = mixed |> Seq.findIndex (fst >> (=) id)
            mixed.RemoveAt index
            let dest = int ((bigint index + value) % bigint mixed.Count)
            mixed.Insert((dest + mixed.Count) % mixed.Count, p)

    let zero = mixed |> Seq.findIndex (snd >> (=) 0I)

    [ 1000; 2000; 3000 ]
    |> List.sumBy (fun d -> snd mixed[(zero + d) % mixed.Count])
