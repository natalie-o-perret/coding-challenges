#load "../Solver.fsx"
let solve input = Day16.solve input 2

assert
    (solve "Valve AA has flow rate=0; tunnel leads to valve BB\nValve BB has flow rate=3; tunnel leads to valve AA" = 72)

let disconnected =
    "Valve AA has flow rate=0; tunnel leads to valve ZZ\nValve ZZ has flow rate=3; tunnel leads to valve AA\n"
    + ([ for i in 0..69 do
             let name = sprintf "B%c%c" (char (int 'A' + i / 26)) (char (int 'A' + i % 26))
             yield sprintf "Valve %s has flow rate=1; tunnel leads to valve %s" name name ]
       |> String.concat "\n")

assert (solve disconnected = 72)
printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))
