open System
open System.IO

let solve (text: string) size =
    let seed = text.Trim()

    if
        seed.Length = 0
        || (seed |> Seq.exists (fun c -> c <> '0' && c <> '1'))
        || size <= 0
    then
        invalidArg "text" "Invalid seed or size"

    let lengths = ResizeArray<int>([ seed.Length ])

    while lengths[lengths.Count - 1] < size do
        lengths.Add(Checked.(+) (Checked.(*) 2 lengths[lengths.Count - 1]) 1)

    let rec parity level count =
        if level = 0 then
            seed.Substring(0, count) |> Seq.fold (fun p c -> p ^^^ (int c - int '0')) 0
        else
            let n = lengths[level - 1]

            if count <= n then
                parity (level - 1) count
            else
                let rest = count - n - 1
                parity (level - 1) (n - rest) ^^^ (rest % 2)

    let block = size &&& -size

    [| for i in 0..block .. size - 1 ->
           char (
               int '0'
               + (parity (lengths.Count - 1) i
                  ^^^ parity (lengths.Count - 1) (i + block)
                  ^^^ (if block > 1 then 1 else 0))
           ) |]
    |> String

assert (solve "10000" 20 = "01100")
assert (solve "1" 3 = "100")

solve
    (File.ReadAllText "../input.txt")
    (if Path.GetFileName(Environment.CurrentDirectory) = "02" then
         35651584
     else
         272)
|> printfn "F#: %s"
