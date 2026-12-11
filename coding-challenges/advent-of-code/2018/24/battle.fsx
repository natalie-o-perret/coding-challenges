module Battle

open System
open System.Text.RegularExpressions

type Group =
    { Team: int
      Units: bigint
      HP: bigint
      Attack: bigint
      Kind: string
      Initiative: int
      Weak: Set<string>
      Immune: Set<string> }

let parse (source: string) =
    let mutable team = -1
    let groups = ResizeArray<Group>()

    for raw in source.Split('\n') do
        let line = raw.Trim()

        if line = "Immune System:" then
            team <- 0
        elif line = "Infection:" then
            team <- 1
        elif line <> "" then
            let m =
                Regex.Match(
                    line,
                    @"^(\d+) units each with (\d+) hit points(?: \(([^)]+)\))? with an attack that does (\d+) ([a-z]+) damage at initiative (\d+)$"
                )

            if not m.Success || team < 0 then
                failwith "Invalid group"

            let number (i: int) =
                let n = bigint.Parse m.Groups.[i].Value

                if n <= 0I then
                    failwith "Positive values required"

                n

            let mutable weak = Set.empty
            let mutable immune = Set.empty

            for trait in m.Groups.[3].Value.Split("; ") do
                if trait.StartsWith("weak to ") then
                    weak <- Set.union weak (Set.ofArray (trait.Substring(8).Split(", ")))
                elif trait.StartsWith("immune to ") then
                    immune <- Set.union immune (Set.ofArray (trait.Substring(10).Split(", ")))
                elif trait <> "" then
                    failwith "Invalid trait"

            let g =
                { Team = team
                  Units = number 1
                  HP = number 2
                  Attack = number 4
                  Kind = m.Groups.[5].Value
                  Initiative = int (number 6)
                  Weak = weak
                  Immune = immune }

            if
                not (Set.intersect weak immune).IsEmpty
                || (groups |> Seq.exists (fun h -> h.Initiative = g.Initiative))
            then
                failwith "Conflicting traits or initiative"

            groups.Add g

    if
        not (groups |> Seq.exists (fun g -> g.Team = 0))
        || not (groups |> Seq.exists (fun g -> g.Team = 1))
    then
        failwith "Both armies required"

    groups.ToArray()

let fight (groups: Group array) boost =
    let units = groups |> Array.map (fun g -> g.Units)

    let power i =
        units.[i] * (groups.[i].Attack + if groups.[i].Team = 0 then boost else 0I)

    let damage i j =
        if groups.[j].Immune.Contains groups.[i].Kind then
            0I
        else
            power i * (if groups.[j].Weak.Contains groups.[i].Kind then 2I else 1I)

    let mutable result = None

    while result.IsNone do
        let alive = [| 0 .. groups.Length - 1 |] |> Array.filter (fun i -> units.[i] > 0I)

        if alive |> Array.forall (fun i -> groups.[i].Team = groups.[alive.[0]].Team) then
            result <- Some(groups.[alive.[0]].Team, Array.sum units)
        else
            let chosen = Collections.Generic.HashSet<int>()
            let targets = ResizeArray<int * int>()

            for i in alive |> Array.sortByDescending (fun i -> power i, groups.[i].Initiative) do
                let candidates =
                    alive
                    |> Array.filter (fun j ->
                        groups.[i].Team <> groups.[j].Team && not (chosen.Contains j) && damage i j > 0I)

                if candidates.Length > 0 then
                    let j =
                        candidates |> Array.maxBy (fun j -> damage i j, power j, groups.[j].Initiative)

                    chosen.Add j |> ignore
                    targets.Add(i, j)

            let mutable killed = 0I

            for i, j in targets |> Seq.sortByDescending (fun (i, _) -> groups.[i].Initiative) do
                let loss = min units.[j] (damage i j / groups.[j].HP)
                units.[j] <- units.[j] - loss
                killed <- killed + loss

            if killed = 0I then
                result <- Some(-1, Array.sum units)

    result.Value

let minimumWinningBoost (groups: Group array) =
    // The bound fixes every possible power ordering and makes immune hits kill whole groups.
    let bound =
        1I
        + max
            ((groups |> Array.maxBy (fun g -> g.Units)).Units
             * (groups |> Array.maxBy (fun g -> g.Attack)).Attack)
            (groups
             |> Array.filter (fun g -> g.Team = 1)
             |> Array.map (fun g -> g.Units * g.HP)
             |> Array.max)

    let mutable boost = 0I
    let mutable answer = None

    while answer.IsNone && boost <= bound do
        let winner, n = fight groups boost

        if winner = 0 then
            answer <- Some n

        boost <- boost + 1I

    match answer with
    | Some n -> n
    | None -> failwith "No winning boost"

let check () =
    let nonmonotonic =
        "Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1"

    let groups = parse nonmonotonic
    assert ((fight groups 0I |> snd) = 16I)
    assert (fight groups 11I = (0, 5I))
    assert ((fight groups 14I |> fst) = -1)
    assert (minimumWinningBoost groups = 5I)

    let win =
        "Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1"

    assert (fight (parse win) 0I = (0, 1I))
    assert (minimumWinningBoost (parse win) = 1I)
    assert (fight (parse (win.Replace("10 fire", "1 fire"))) 0I = (-1, 2I))
