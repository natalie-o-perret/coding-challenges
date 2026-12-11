#load "../../common/Knot.fsx"

let solve (source: string) =
    Knot.hash (source.TrimEnd('\r', '\n'))
    |> Array.map (fun b -> b.ToString("x2"))
    |> String.concat ""

assert (solve "" = "a2582a3a0e66e6e86e3812dcb672a272")
assert (solve "1,2,3\n" = "3efbe78a8d82f29979031a4aa0b16a9d")
printfn "F#: %s" (solve (System.IO.File.ReadAllText "../input.txt"))
