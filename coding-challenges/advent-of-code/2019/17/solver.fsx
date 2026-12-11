module Solver

#load "../Intcode.fsx"
open System

let directions = [| 0, -1; 1, 0; 0, 1; -1, 0 |]
let add (x, y) (dx, dy) = x + dx, y + dy

let parseMap (text: string) =
    let rows = text.TrimEnd('\n').Split('\n')

    if
        rows.Length = 0
        || rows.[0].Length = 0
        || Array.exists (fun (s: string) -> s.Length <> rows.[0].Length) rows
    then
        failwith "Invalid map shape"

    let mutable scaffold = Set.empty
    let robots = ResizeArray<_>()

    for y in 0 .. rows.Length - 1 do
        for x in 0 .. rows.[y].Length - 1 do
            let tile = rows.[y].[x]

            if not (".#^>v<".Contains tile) then
                failwith "Invalid map tile"

            if tile <> '.' then
                scaffold <- Set.add (x, y) scaffold

            let d = "^>v<".IndexOf tile

            if d >= 0 then
                robots.Add((x, y), d)

    if robots.Count <> 1 then
        failwith "Expected one robot"

    let p, d = robots.[0]
    scaffold, p, d

let camera program =
    let output = Intcode.execute program Seq.empty

    if Array.exists (fun n -> n < 0L || n > 127L) output then
        failwith "Invalid camera output"

    output |> Array.map char |> String |> parseMap

let alignment scaffold =
    scaffold
    |> Seq.filter (fun p -> directions |> Array.forall (fun d -> Set.contains (add p d) scaffold))
    |> Seq.sumBy (fun (x, y) -> x * y)

type Candidate =
    { Tokens: string list
      Position: int * int
      Direction: int
      Covered: Set<int * int> }

let apply scaffold p d visited tokens =
    let rec run p d visited tokens =
        match tokens with
        | [] ->
            Some
                { Tokens = []
                  Position = p
                  Direction = d
                  Covered = visited }
        | turn :: rest when turn = "L" || turn = "R" -> run p ((d + (if turn = "R" then 1 else 3)) % 4) visited rest
        | token :: rest ->
            match Int32.TryParse token with
            | true, count when count > 0 ->
                let mutable p, covered, valid = p, visited, true

                for _ in 1..count do
                    p <- add p directions.[d]

                    if not (Set.contains p scaffold) then
                        valid <- false

                    covered <- Set.add p covered

                if valid then run p d covered rest else None
            | _ -> None

    run p d visited tokens

let rec candidates scaffold p d visited tokens =
    let result = ResizeArray<Candidate>()

    for turn, change in [ "L", 3; "R", 1 ] do
        let direction = (d + change) % 4
        let delta = directions.[direction]
        let mutable q, covered, count, walking = p, visited, 0, true

        while walking && Set.contains (add q delta) scaffold do
            q <- add q delta
            count <- count + 1
            covered <- Set.add q covered
            let following = tokens @ [ turn; string count ]

            if (String.concat "," following).Length > 20 then
                walking <- false
            else
                let turnable =
                    [ 1; 3 ]
                    |> List.exists (fun t -> Set.contains (add q directions.[(direction + t) % 4]) scaffold)

                if turnable || covered = scaffold then
                    result.Add
                        { Tokens = following
                          Position = q
                          Direction = direction
                          Covered = covered }

                    result.AddRange(candidates scaffold q direction covered following)

    result.ToArray()

let rec genericCandidates scaffold p d visited (tokens: string list) =
    let actions = ResizeArray<Candidate>()
    let last = List.tryLast tokens |> Option.defaultValue ""

    let addAction token q heading covered =
        actions.Add
            { Tokens = [ token ]
              Position = q
              Direction = heading
              Covered = covered }

    if last <> "R" && (tokens |> List.rev |> List.truncate 2) <> [ "L"; "L" ] then
        addAction "L" p ((d + 3) % 4) visited

    if last <> "L" && last <> "R" then
        addAction "R" p ((d + 1) % 4) visited

    if tokens.IsEmpty || last = "L" || last = "R" then
        let mutable q, covered, count = p, visited, 0

        while Set.contains (add q directions.[d]) scaffold do
            q <- add q directions.[d]
            count <- count + 1
            covered <- Set.add q covered
            addAction (string count) q d covered

    let result = ResizeArray<Candidate>()
    let mutable complete = None

    for action in actions do
        if complete.IsNone then
            let following = tokens @ action.Tokens

            if (String.concat "," following).Length <= 20 then
                let c = { action with Tokens = following }

                if c.Covered = scaffold then
                    complete <- Some c
                else
                    result.Add c
                    let children = genericCandidates scaffold c.Position c.Direction c.Covered following

                    match children |> Array.tryFind (fun child -> child.Covered = scaffold) with
                    | Some child -> complete <- Some child
                    | None -> result.AddRange children

    match complete with
    | Some c -> [| c |]
    | None -> result.ToArray()

let validate scaffold start direction (main: int list) (routines: string list array) =
    if
        main.IsEmpty
        || main.Length > 10
        || routines.Length <> 3
        || Array.exists (fun (r: string list) -> r.IsEmpty || (String.concat "," r).Length > 20) routines
        || List.exists (fun i -> i < 0 || i > 2) main
    then
        failwith "Invalid movement routines"

    let tokens = main |> List.collect (fun i -> routines.[i])

    match apply scaffold start direction (Set.singleton start) tokens with
    | Some c when c.Covered = scaffold -> ()
    | _ -> failwith "Route does not cover scaffold"

let plan scaffold start direction =
    let rec search p d visited (routines: string list array) (main: int list) generic =
        if visited = scaffold && routines.Length > 0 then
            Some(main, Array.init 3 (fun i -> routines.[if i < routines.Length then i else 0]))
        elif main.Length >= 10 then
            None
        else
            let mutable answer = None

            for index in 0 .. routines.Length - 1 do
                if answer.IsNone then
                    match apply scaffold p d visited routines.[index] with
                    | Some c when (c.Position, c.Direction, c.Covered) <> (p, d, visited) ->
                        answer <- search c.Position c.Direction c.Covered routines (main @ [ index ]) generic
                    | _ -> ()

            if answer.IsNone && routines.Length < 3 then
                let options =
                    (if generic then genericCandidates else candidates) scaffold p d visited []
                    |> Array.sortBy (fun c ->
                        -c.Covered.Count, -(String.concat "," c.Tokens).Length, String.concat "," c.Tokens)

                for c in options do
                    if
                        answer.IsNone
                        && not (Array.contains c.Tokens routines)
                        && (c.Position, c.Direction, c.Covered) <> (p, d, visited)
                    then
                        answer <-
                            search
                                c.Position
                                c.Direction
                                c.Covered
                                (Array.append routines [| c.Tokens |])
                                (main @ [ routines.Length ])
                                generic

            answer

    let main, routines =
        search start direction (Set.singleton start) [||] [] false
        |> Option.orElseWith (fun () -> search start direction (Set.singleton start) [||] [] true)
        |> Option.defaultWith (fun () -> failwith "No covering route fits movement limits")

    validate scaffold start direction main routines
    main, routines

let solve text part =
    let program = Intcode.parse text
    let scaffold, start, direction = camera program

    if part = 1 then
        string (alignment scaffold)
    else
        let main, routines = plan scaffold start direction

        let commands =
            String.concat "," (main |> List.map (fun i -> string "ABC".[i]))
            + "\n"
            + String.concat "\n" (routines |> Array.map (String.concat ","))
            + "\nn\n"

        program.[0] <- 2L
        let output = Intcode.execute program (commands |> Seq.map int64)

        if output.Length = 0 || Array.last output <= 255L then
            failwith "No dust output"

        string (Array.last output)

let selfTest () =
    let scaffold, _, _ =
        parseMap
            "..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n"

    assert (alignment scaffold = 76)

    for text in [ "..#\n..#\n^##\n"; "##^##\n#.#.#\n#####\n"; "#\n#\n^\n"; ".#.\n#^#\n" ] do
        let scaffold, start, direction = parseMap text
        let main, routines = plan scaffold start direction
        validate scaffold start direction main routines

    let scaffold, start, direction = parseMap "#\n#\n^\n"
    validate scaffold start direction [ 0 ] (Array.create 3 [ "2"; "L" ])

    let following =
        apply scaffold start direction (Set.singleton start) [ "2"; "L"; "L"; "2" ]

    assert (following.Value.Position = start)
