#load "Common.fsx"

open System
open System.Numerics
open System.Collections.Generic
open System.Text.RegularExpressions
open Microsoft.FSharp.Core.Operators.Checked
open Common

let day23 input part =
    let rows = lines input

    require
        (rows.Length >= 5
         && rows[0] = "#############"
         && Regex.IsMatch(rows[1], @"^#[.ABCD]{11}#$")
         && rows[rows.Length - 1] = "#########")
        "Invalid burrow"

    let roomRows =
        ResizeArray(
            rows[2 .. rows.Length - 2]
            |> Array.mapi (fun i r ->
                require
                    (Regex.IsMatch(
                        r,
                        if i = 0 then
                            @"^###[.ABCD]#[.ABCD]#[.ABCD]#[.ABCD]###$"
                        else
                            @"^#[.ABCD]#[.ABCD]#[.ABCD]#[.ABCD]#$"
                    ))
                    "Invalid room row"

                r |> Seq.filter (fun c -> c = '.' || c >= 'A' && c <= 'D') |> Seq.toArray)
        )

    require (roomRows.Count = 2 || roomRows.Count = 4) "Expected room depth two or four"

    if part = 2 && roomRows.Count = 2 then
        roomRows.Insert(1, "DCBA".ToCharArray())
        roomRows.Insert(2, "DBAC".ToCharArray())

    let depth = roomRows.Count

    let start =
        rows[1][1..11]
        + String(
            [| for r = 0 to 3 do
                   for row in roomRows do
                       row[r] |]
        )

    let doors, stops = [| 2; 4; 6; 8 |], [| 0; 1; 3; 5; 7; 9; 10 |]
    let energy = [| 1L; 10L; 100L; 1000L |]

    require
        (doors |> Array.forall (fun d -> start[d] = '.')
         && [| 0..3 |]
            |> Array.forall (fun r -> start |> Seq.filter ((=) (char (int 'A' + r))) |> Seq.length = depth))
        "Invalid amphipod counts or doorway occupancy"

    let at room d = 11 + room * depth + d

    for r = 0 to 3 do
        let mutable occupied = false

        for d = 0 to depth - 1 do
            if start[at r d] <> '.' then
                occupied <- true
            else
                require (not occupied) "Room contains an inaccessible hole"

    let goal =
        String('.', 11)
        + String.concat
            ""
            [ for r = 0 to 3 do
                  String(char (int 'A' + r), depth) ]

    let clear (state: string) fromX toX =
        let direction = sign (toX - fromX)

        if direction = 0 then
            true
        else
            seq { fromX + direction .. direction .. toX }
            |> Seq.forall (fun x -> state[x] = '.')

    let home (state: string) room =
        let mutable result = -1
        let mutable valid = true

        for d = 0 to depth - 1 do
            let c = state[at room d]

            if c = '.' then
                result <- d
            elif c <> char (int 'A' + room) then
                valid <- false

        if valid then result else -1

    let distances = Dictionary<string, int64>()
    distances[start] <- 0L
    let queue = PriorityQueue<string, int64>()
    queue.Enqueue(start, 0L)
    let mutable answer = None

    while queue.Count > 0 && answer.IsNone do
        let mutable state = ""
        let mutable cost = 0L
        queue.TryDequeue(&state, &cost) |> ignore

        if cost = distances[state] then
            if state = goal then
                answer <- Some cost
            else
                let move fromPos toPos steps =
                    let chars = state.ToCharArray()
                    let c = chars[fromPos]
                    chars[fromPos] <- '.'
                    chars[toPos] <- c
                    let next = String chars
                    let total = cost + int64 steps * energy[int c - int 'A']

                    let previous =
                        match distances.TryGetValue next with
                        | true, n -> n
                        | _ -> Int64.MaxValue

                    if total < previous then
                        distances[next] <- total
                        queue.Enqueue(next, total)

                for x in stops do
                    if state[x] <> '.' then
                        let room = int state[x] - int 'A'
                        let d = home state room

                        if d >= 0 && clear state x doors[room] then
                            move x (at room d) (abs (x - doors[room]) + d + 1)

                for room = 0 to 3 do
                    let mutable d = 0

                    while d < depth && state[at room d] = '.' do
                        d <- d + 1

                    if d < depth then
                        let fromPos = at room d
                        let destination = int state[fromPos] - int 'A'

                        if
                            destination <> room
                            || not (
                                [| d .. depth - 1 |]
                                |> Array.forall (fun i -> state[at room i] = state[fromPos])
                            )
                        then
                            let target = home state destination

                            if destination <> room && target >= 0 && clear state doors[room] doors[destination] then
                                move
                                    fromPos
                                    (at destination target)
                                    (d + target + 2 + abs (doors[room] - doors[destination]))

                            for x in stops do
                                if clear state doors[room] x then
                                    move fromPos x (d + 1 + abs (doors[room] - x))

    require answer.IsSome "Burrow has no solution"
    string answer.Value

type Instruction =
    { Op: string
      A: int
      B: int
      Literal: bigint }

type Registers = bigint * bigint * bigint * bigint

let execute (block: Instruction array) (w, x, y, z) (digit: int) : Registers =
    let r = [| w; x; y; z |]

    for i in block do
        let value = if i.B < 0 then i.Literal else r[i.B]

        r[i.A] <-
            match i.Op with
            | "inp" -> bigint digit
            | "add" -> r[i.A] + value
            | "mul" -> r[i.A] * value
            | "div" when value <> 0I -> r[i.A] / value
            | "mod" when r[i.A] >= 0I && value > 0I -> r[i.A] % value
            | "eql" -> if r[i.A] = value then 1I else 0I
            | _ -> raise (ArithmeticException "Invalid ALU division or modulo")

    r[0], r[1], r[2], r[3]

let day24 input part =
    let register (s: string) =
        if s.Length = 1 then "wxyz".IndexOf s[0] else -1

    let instructions =
        lines input
        |> Array.map (fun line ->
            let words = line.Split(' ', StringSplitOptions.RemoveEmptyEntries)
            require (words.Length >= 2 && register words[1] >= 0) "Invalid ALU destination"
            let op = words[0]

            require
                ((if op = "inp" then
                      words.Length = 2
                  else
                      words.Length = 3 && List.contains op [ "add"; "mul"; "div"; "mod"; "eql" ]))
                "Invalid ALU instruction"

            let b = if op = "inp" then -1 else register words[2]

            { Op = op
              A = register words[1]
              B = b
              Literal =
                if op = "inp" || b >= 0 then
                    0I
                else
                    BigInteger.Parse words[2] })

    require (instructions.Length > 0) "Empty ALU program"

    let firstInput =
        instructions
        |> Array.tryFindIndex (fun instruction -> instruction.Op = "inp")
        |> Option.defaultValue instructions.Length

    let prelude = instructions |> Array.take firstInput
    let initial = execute prelude (0I, 0I, 0I, 0I) 0
    let blocks = ResizeArray<Instruction array>()
    let mutable start = firstInput

    for i = firstInput + 1 to instructions.Length do
        if i = instructions.Length || instructions[i].Op = "inp" then
            blocks.Add instructions[start .. i - 1]
            start <- i

    let pattern =
        [| "inp w"
           "mul x 0"
           "add x z"
           "mod x 26"
           "div z ?"
           "add x ?"
           "eql x w"
           "eql x 0"
           "mul y 0"
           "add y 25"
           "mul y x"
           "add y 1"
           "mul z y"
           "mul y 0"
           "add y w"
           "add y ?"
           "mul y x"
           "add z y" |]

    let matches instruction (expected: string) =
        let words = expected.Split ' '

        instruction.Op = words[0]
        && instruction.A = register words[1]
        && (words.Length = 2
            || (if words[2] = "?" then
                    instruction.B < 0
                else
                    let r = register words[2] in

                    if r >= 0 then
                        instruction.B = r
                    else
                        instruction.B < 0 && instruction.Literal = BigInteger.Parse words[2]))

    let _, _, _, initialZ = initial

    let mutable canonical =
        initialZ = 0I
        && blocks
           |> Seq.forall (fun b ->
               b.Length = 18
               && b
                  |> Array.mapi (fun i instruction -> matches instruction pattern[i])
                  |> Array.forall id)

    let stack = Stack<int * bigint>()
    let pairs = ResizeArray<int * int * bigint>()

    if canonical then
        for i = 0 to blocks.Count - 1 do
            if canonical then
                let b = blocks[i]
                let divisor, offset, pushed = b[4].Literal, b[5].Literal, b[15].Literal

                if pushed < 0I || pushed > 16I then
                    canonical <- false
                elif divisor = 1I && offset > 9I then
                    stack.Push(i, pushed)
                elif divisor = 26I && offset < 0I && offset >= -25I && stack.Count > 0 then
                    let index, addend = stack.Pop()
                    pairs.Add(index, i, addend + offset)
                else
                    canonical <- false

        canonical <- canonical && stack.Count = 0

    let result =
        if canonical then
            let digits = Array.create blocks.Count '0'

            for push, pop, offset in pairs do
                let choices = if part = 1 then [ 9..-1..1 ] else [ 1..9 ]

                let choice =
                    choices
                    |> List.tryFind (fun d -> let other = bigint d + offset in other >= 1I && other <= 9I)

                require choice.IsSome "No accepted model number"
                let digit = choice.Value
                digits[push] <- char (int '0' + digit)
                digits[pop] <- char (int '0' + int (bigint digit + offset))

            String digits
        else
            let mutable states = Dictionary<Registers, string>()
            states[initial] <- ""

            for block in blocks do
                let next = Dictionary<Registers, string>()

                for KeyValue(state, prefix) in states do
                    for digit = 1 to 9 do
                        let after =
                            try
                                Some(execute block state digit)
                            with :? ArithmeticException ->
                                None

                        match after with
                        | None -> ()
                        | Some after ->
                            let model = prefix + string digit

                            match next.TryGetValue after with
                            | true, old when
                                (if part = 1 then
                                     String.CompareOrdinal(model, old) <= 0
                                 else
                                     String.CompareOrdinal(model, old) >= 0)
                                ->
                                ()
                            | _ -> next[after] <- model

                states <- next

            let accepted =
                states
                |> Seq.choose (fun (KeyValue((_, _, _, z), model)) -> if z = 0I then Some model else None)
                |> Seq.sort
                |> Seq.toArray

            require (accepted.Length > 0) "No accepted model number"
            if part = 1 then Array.last accepted else accepted[0]

    require
        (result.Length = blocks.Count
         && result |> Seq.forall (fun c -> c >= '1' && c <= '9'))
        "Invalid model digits"

    let mutable verify = execute prelude (0I, 0I, 0I, 0I) 0

    for i = 0 to blocks.Count - 1 do
        verify <- execute blocks[i] verify (int result[i] - int '0')

    let _, _, _, z = verify
    require (z = 0I) "Model failed ALU verification"
    result

let day25 input _ =
    let rows = lines input

    require
        (rows.Length > 0
         && rows[0].Length > 0
         && rows
            |> Array.forall (fun r ->
                r.Length = rows[0].Length
                && r |> Seq.forall (fun c -> c = '.' || c = '>' || c = 'v')))
        "Invalid sea floor"

    let h, w = rows.Length, rows[0].Length
    let mutable state = String.concat "" rows
    let seen = HashSet<string>()
    seen.Add state |> ignore
    let mutable step = 0I
    let mutable answer = None

    while answer.IsNone do
        step <- step + 1I
        let mutable moved = false
        let east = state.ToCharArray()

        for y = 0 to h - 1 do
            for x = 0 to w - 1 do
                if state[y * w + x] = '>' && state[y * w + (x + 1) % w] = '.' then
                    east[y * w + x] <- '.'
                    east[y * w + (x + 1) % w] <- '>'
                    moved <- true

        let south = Array.copy east

        for y = 0 to h - 1 do
            for x = 0 to w - 1 do
                if east[y * w + x] = 'v' && east[((y + 1) % h) * w + x] = '.' then
                    south[y * w + x] <- '.'
                    south[((y + 1) % h) * w + x] <- 'v'
                    moved <- true

        if not moved then
            answer <- Some step
        else
            state <- String south
            require (seen.Add state) "Sea cucumbers enter a nonsettling cycle"

    string answer.Value
