module Day

#load "../Intcode.fsx"

open System
open System.Collections.Generic

let instructions run =
    [ for i, c in "ABC" |> Seq.indexed do
          yield "NOT", c, (if i = 0 then 'J' else 'T')

          if i > 0 then
              yield "OR", 'T', 'J'
      yield "AND", 'D', 'J'
      if run then
          yield! [ "NOT", 'E', 'T'; "NOT", 'T', 'T'; "OR", 'H', 'T'; "AND", 'T', 'J' ] ]

let validate code run =
    assert (List.length code <= 15)

    for mask in 0..511 do
        let registers = Dictionary<char, bool>()
        "ABCDEFGHI" |> Seq.iteri (fun i c -> registers[c] <- (mask &&& (1 <<< i)) <> 0)
        registers['T'] <- false
        registers['J'] <- false

        let expected =
            registers['D']
            && not (registers['A'] && registers['B'] && registers['C'])
            && (not run || registers['E'] || registers['H'])

        for op, source, target in code do
            let a, b = registers[source], registers[target]

            registers[target] <-
                (match op with
                 | "NOT" -> not a
                 | "AND" -> a && b
                 | "OR" -> a || b
                 | _ -> failwith "Invalid spring operation")

        assert (registers['J'] = expected)

let script run =
    let code = instructions run
    validate code run

    String.concat "" [ for op, s, t in code -> sprintf "%s %c %c\n" op s t ]
    + (if run then "RUN\n" else "WALK\n")

let answer text part2 =
    let output = Intcode.execute (Intcode.parse text) (script part2 |> Seq.map int64)

    if output.Length = 0 || output[output.Length - 1] <= 255L then
        failwith "Springdroid did not report hull damage"

    output[output.Length - 1]

let checks () =
    Intcode.selfTest ()
    validate (instructions false) false
    validate (instructions true) true
    assert (answer "3,0,1001,0,256,0,4,0,99" false = 334L)
    assert (answer "3,0,1001,0,256,0,4,0,99" true = 334L)
