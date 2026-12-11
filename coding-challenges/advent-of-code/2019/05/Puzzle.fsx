#load "../Intcode.fsx"
open Intcode

let solve text part =
    let outputs = execute (parse text) [ if part = 1 then 1L else 5L ]

    if
        outputs.Length = 0
        || (part = 1 && (outputs[.. outputs.Length - 2] |> Array.exists ((<>) 0L)))
    then
        failwith "failed diagnostic"

    Array.last outputs

let check () =
    solve "3,0,4,0,99" 1 = 1L
    && solve "3,0,4,0,99" 2 = 5L
    && execute [ 3L; 9L; 8L; 9L; 10L; 9L; 4L; 9L; 99L; -1L; 8L ] [ 8L ] = [| 1L |]
