#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day20 input 2

let identity =
    System.String(Array.init 512 (fun i -> if i &&& 16 <> 0 then '#' else '.'))

assert (solve (identity + "\n\n#") = "1")
assert (Common.rejects (fun () -> solve (System.String('#', 512) + "\n\n.")))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))
