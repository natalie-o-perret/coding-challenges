#load "../Solver.fsx"
let solve input = Day22.solve input 2
assert (solve "   ..\n   ..\n ......\n ......\n   ..\n   ..\n   ..\n   ..\n\n8R8L" = 1016)

assert
    (solve
        "        ...#\n        .#..\n        #...\n        ....\n...#.......#\n........#...\n..#....#....\n..........#.\n        ...#....\n        .....#..\n        .#......\n        ......#.\n\n10R5L5R10L4R5L5" = 5031)

printfn "F#: %O" (solve (System.IO.File.ReadAllText "../input.txt"))
