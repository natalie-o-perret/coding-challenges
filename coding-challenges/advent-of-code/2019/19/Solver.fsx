module Day

#load "../Intcode.fsx"

let beam program x y =
    match Intcode.execute program [ int64 x; int64 y ] with
    | [| 0L |] -> false
    | [| 1L |] -> true
    | _ -> failwith "Beam must return one boolean"

let square probe size =
    if size <= 0 then
        failwith "Invalid square size"

    let mutable previous, older = [||], [||]
    let mutable diagonal = 0
    let mutable result = None

    while result.IsNone do
        let current = Array.zeroCreate (diagonal + 1)

        for x in 0..diagonal do
            let y = diagonal - x

            if probe x y then
                let left = if x > 0 then previous[x - 1] else 0
                let up = if y > 0 then previous[x] else 0
                let corner = if x > 0 && y > 0 then older[x - 1] else 0
                current[x] <- 1 + min left (min up corner)

                if current[x] >= size && result.IsNone then
                    result <- Some((x - size + 1) * 10000 + y - size + 1)

        older <- previous
        previous <- current
        diagonal <- diagonal + 1

    result.Value

let answer text part2 =
    let program = Intcode.parse text
    let probe = beam program

    if part2 then
        square probe 100
    else
        [ for y in 0..49 do
              for x in 0..49 -> if probe x y then 1 else 0 ]
        |> List.sum

let checks () =
    Intcode.selfTest ()
    assert (square (fun x y -> x >= y) 3 = 20000)
    assert (square (fun x y -> x >= 2 && y >= 1 && (x, y) <> (3, 2)) 2 = 20003)
    assert (beam (Intcode.parse "3,100,3,101,7,100,101,102,1008,102,0,102,4,102,99") 4 3)
