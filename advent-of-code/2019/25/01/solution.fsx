#load "../../Intcode.fsx"

open System
open System.IO
open System.Text
open System.Text.RegularExpressions
open System.Collections.Generic
open Intcode

let require condition message =
    if not condition then
        invalidOp message

let password text =
    let m = Regex.Match(text, @"typing (\d+) on the keypad")
    if m.Success then Some m.Groups[1].Value else None

let section (text: string) heading =
    text.Replace("\r", "").Split('\n')
    |> Array.skipWhile ((<>) heading)
    |> fun lines ->
        if lines.Length = 0 then
            [||]
        else
            lines
            |> Array.skip 1
            |> Array.takeWhile (fun s -> s.StartsWith("- "))
            |> Array.map (fun s -> s.Substring(2))

let room text =
    let names = Regex.Matches(text, @"^== (.+) ==$", RegexOptions.Multiline)
    require (names.Count > 0) "missing room description"
    let last = names[names.Count - 1]
    let tail = text.Substring(last.Index)
    last.Groups[1].Value, section tail "Doors here lead:", section tail "Items here:"

let exchange vm command =
    match command with
    | Some text ->
        for c in text + "\n" do
            vm.Inputs.Enqueue(int64 c)
    | None -> ()

    let output = StringBuilder()
    let mutable state = Running
    let mutable finished = false
    // shortcut: bounded trials reject non-terminating traps, raise limits for larger adventures
    while not finished && output.Length < 100_000 do
        match runLimited 1_000_000L vm with
        | Output value ->
            require (value >= 0L && value < 128L) "non-ASCII adventure output"
            output.Append(char value) |> ignore
        | event ->
            state <- event
            finished <- true

    output.ToString(), state

let safeItem snapshot item =
    let trial = copy snapshot
    let _, takeState = exchange trial (Some("take " + item))

    if takeState <> Blocked then
        false
    else
        let inventory, invState = exchange trial (Some "inv")

        if
            invState <> Blocked
            || not (Array.contains item (section inventory "Items in your inventory:"))
        then
            false
        else
            let _, dropState = exchange trial (Some("drop " + item))

            if dropState <> Blocked then
                false
            else
                let inventory, invState = exchange trial (Some "inv")

                invState = Blocked
                && not (Array.contains item (section inventory "Items in your inventory:"))

let route (graph: Dictionary<string, Dictionary<string, string>>) start target =
    let queue = Queue<string * string list>()
    let seen = HashSet<string>()
    queue.Enqueue(start, [])
    seen.Add(start) |> ignore
    let mutable answer = None

    while queue.Count > 0 && answer.IsNone do
        let current, path = queue.Dequeue()

        if current = target then
            answer <- Some path
        else
            for KeyValue(direction, neighbour) in graph[current] do
                if seen.Add neighbour then
                    queue.Enqueue(neighbour, path @ [ direction ])

    answer |> Option.defaultWith (fun () -> invalidOp "disconnected adventure map")

let rec subsets vm (held: string array) direction index =
    if index = held.Length then
        exchange (copy vm) (Some direction) |> fst |> password
    else
        let without = copy vm
        require (exchange without (Some("drop " + held[index])) |> snd = Blocked) "could not prepare inventory subset"

        match subsets without held direction (index + 1) with
        | Some code -> Some code
        | None -> subsets vm held direction (index + 1)

let solve source =
    let initial = create (parse source)
    let opening, status = exchange initial None

    match password opening with
    | Some code -> code
    | None ->
        require (status = Blocked) "adventure did not request a command"
        let first, _, _ = room opening
        let snapshots = Dictionary<string, Vm>()
        let descriptions = Dictionary<string, string>()
        let graph = Dictionary<string, Dictionary<string, string>>()
        snapshots[first] <- copy initial
        descriptions[first] <- opening
        graph[first] <- Dictionary()
        let queue = Queue<string>()
        queue.Enqueue first
        let items = ResizeArray<string * string>()
        let mutable checkpoint = None
        let mutable found = None

        while queue.Count > 0 && found.IsNone do
            let current = queue.Dequeue()
            let _, doors, contents = room descriptions[current]

            for item in contents do
                if safeItem snapshots[current] item then
                    items.Add(current, item)

            for direction in doors do
                require (List.contains direction [ "north"; "south"; "east"; "west" ]) "unknown adventure direction"
                let trial = copy snapshots[current]
                let reply, state = exchange trial (Some direction)

                match password reply with
                | Some code -> found <- Some code
                | None ->
                    require (state = Blocked) "movement did not return to a prompt"

                    if reply.Contains("Alert!") then
                        checkpoint <- Some(current, direction)
                    else
                        let destination, _, _ = room reply
                        graph[current][direction] <- destination

                        if not (snapshots.ContainsKey destination) then
                            snapshots[destination] <- trial
                            descriptions[destination] <- reply
                            graph[destination] <- Dictionary()
                            queue.Enqueue destination

        match found with
        | Some code -> code
        | None ->
            let destination, direction =
                checkpoint
                |> Option.defaultWith (fun () -> invalidOp "pressure floor not found")

            let vm = copy initial
            let mutable current = first

            let travel target =
                for direction in route graph current target do
                    let reply, state = exchange vm (Some direction)
                    require (state = Blocked) "failed to follow explored route"
                    let name, _, _ = room reply
                    current <- name

                require (current = target) "route reached the wrong room"

            for location, item in items do
                travel location
                require (exchange vm (Some("take " + item)) |> snd = Blocked) "could not collect safe item"

            travel destination
            let inventory, state = exchange vm (Some "inv")
            let held = section inventory "Items in your inventory:"
            require (state = Blocked && Set.ofArray held = (items |> Seq.map snd |> Set.ofSeq)) "inventory mismatch"

            subsets vm held direction 0
            |> Option.defaultWith (fun () -> invalidOp "no inventory subset passed the pressure floor")

selfTest ()

assert
    (password "typing 98765 on the keypad" = Some "98765"
     && password "Room 42" = None)

let name, _, _ =
    room "== Old ==\n\n== Dock ==\nDoors here lead:\n- east\n\nItems here:\n- coin\n"

assert (name = "Dock")
assert (exchange (create [ 1105L; 1L; 0L ]) None |> snd = Running)
printfn "F#: %s" (solve (File.ReadAllText "../input.txt"))
