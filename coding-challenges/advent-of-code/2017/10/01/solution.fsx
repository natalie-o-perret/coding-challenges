#load "../../common/Knot.fsx"

let solve (source: string) =
    let lengths = source.TrimEnd('\r', '\n').Split(',') |> Array.map int

    if lengths |> Array.exists (fun n -> n < 0 || n > 256) then
        failwith "invalid knot length"

    let ring = Knot.sparse lengths 256 1
    ring[0] * ring[1]

assert ((Knot.sparse [| 3; 4; 1; 5 |] 5 1)[0..1] = [| 3; 4 |])
assert (solve "1,2,3" = 0)
printfn "F#: %d" (solve (System.IO.File.ReadAllText "../input.txt"))
