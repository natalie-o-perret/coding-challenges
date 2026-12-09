#load "../../common/Vm.fsx"
open System.IO
assert (Vm.recover "set a 1\nadd a 2\nmul a a\nmod a 5\nsnd a\nset a 0\nrcv a\njgz a -1\nset a 1\njgz a -2" = 4L)
assert (Vm.duet "snd 1\nsnd 2\nsnd p\nrcv a\nrcv b\nrcv c\nrcv d" = 3L)
File.ReadAllText "../input.txt" |> Vm.recover |> printfn "F#: %d"
