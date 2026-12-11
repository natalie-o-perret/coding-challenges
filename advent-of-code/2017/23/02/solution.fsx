#load "../../common/Vm.fsx"
open System.IO
assert (Vm.mulCount "set h 2\nmul h 3\nsub h -1" = 1L)
assert (Vm.coprocessor "set h 2\nmul h 3\nsub h -1" = 7L)
File.ReadAllText "../input.txt" |> Vm.coprocessor |> printfn "F#: %d"
