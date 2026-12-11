#load "../../fsharp/Days17To22.fsx"

open System.IO
open Days17To22

let solve input = day19 input 2
assert (solve "--- scanner 0 ---\n0,0,0" = "0")

assert
    ((orientations [| { X = 1L; Y = 2L; Z = 3L } |]
      |> Array.map Array.head
      |> Array.distinct)
        .Length = 24)

printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))
