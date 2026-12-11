#load "../../common/assembunny.fsx"

open System
open System.IO

assert (Assembunny.solve "cpy 41 a\ninc a\ninc a\ndec a\njnz a 2\ndec a" 0L = 42L)
assert (Assembunny.solve "cpy c a" 1L = 1L)

Assembunny.solve
    (File.ReadAllText "../input.txt")
    (if Path.GetFileName(Environment.CurrentDirectory) = "02" then
         1L
     else
         0L)
|> printfn "F#: %d"
