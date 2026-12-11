#load "../Solver.fsx"
let solve input = Day11.solve input 2

assert
    (solve
        "Monkey 0:\n Starting items: 0\n Operation: new = old + 1\n Test: divisible by 2\n If true: throw to monkey 1\n If false: throw to monkey 0\n\nMonkey 1:\n Starting items:\n Operation: new = old + 0\n Test: divisible by 1\n If true: throw to monkey 0\n If false: throw to monkey 0" = 200000000I)

printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))
