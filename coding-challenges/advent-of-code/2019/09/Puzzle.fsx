#load "../Intcode.fsx"
open Intcode

let solve text part =
    execute (parse text) [ int64 part ] |> Array.last

let check () =
    let quine =
        [| 109L
           1L
           204L
           -1L
           1001L
           100L
           1L
           100L
           1008L
           100L
           16L
           101L
           1006L
           101L
           0L
           99L |]

    execute quine [] = quine
    && execute [ 1102L; 34915192L; 34915192L; 7L; 4L; 7L; 99L; 0L ] [] = [| 1219070632396864L |]
    && solve "109,1,203,2,204,2,99" 2 = 2L
