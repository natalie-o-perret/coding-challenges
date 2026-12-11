open System
open System.IO
open System.Text.RegularExpressions

let solve (source: string) part2 =
    let mutable enabled = true
    let mutable total = 0I

    for m in Regex.Matches(source, @"mul\(([0-9]{1,3}),([0-9]{1,3})\)|do\(\)|don't\(\)") do
        if m.Value = "do()" then
            enabled <- true
        elif m.Value = "don't()" then
            enabled <- false
        elif enabled || not part2 then
            total <- total + bigint.Parse(m.Groups[1].Value) * bigint.Parse(m.Groups[2].Value)

    total

assert (solve "mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)" false = 47I)
assert (solve "mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)" true = 27I)
printfn "F#: %O" (solve (File.ReadAllText "../input.txt") false)
