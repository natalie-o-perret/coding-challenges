#load "../common.fsx"

assert
    (Common.solve
        "shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag."
        1 = 1I)

printfn "F#: %s" (string (Common.solve (System.IO.File.ReadAllText "../input.txt") 1))
