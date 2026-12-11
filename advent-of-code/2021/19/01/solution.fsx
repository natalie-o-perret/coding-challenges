#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day19 input 1
assert (solve "--- scanner 0 ---\n0,0,0" = "1")

assert
    ((orientations [| { X = 1L; Y = 2L; Z = 3L } |]
      |> Array.map Array.head
      |> Array.distinct)
        .Length = 24)

assert (Common.rejects (fun () -> solve "--- scanner 0 ---\n0,0,0\n\n--- scanner 1 ---\n0,0,0"))
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))
