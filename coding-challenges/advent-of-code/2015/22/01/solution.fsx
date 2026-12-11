open System
open System.IO
open System.Collections.Generic

type State =
    { Hp: int
      Mana: int
      Boss: int
      Shield: int
      Poison: int
      Recharge: int }

let effects s =
    { s with
        Mana = s.Mana + (if s.Recharge > 0 then 101 else 0)
        Boss = s.Boss - (if s.Poison > 0 then 3 else 0)
        Shield = max 0 (s.Shield - 1)
        Poison = max 0 (s.Poison - 1)
        Recharge = max 0 (s.Recharge - 1) }

let leastMana boss damage hard hp mana =
    let start =
        { Hp = hp
          Mana = mana
          Boss = boss
          Shield = 0
          Poison = 0
          Recharge = 0 }

    let mutable queue = Set.singleton (0, start)
    let seen = Dictionary<State, int>()
    let mutable answer = None

    while not (Set.isEmpty queue) && answer.IsNone do
        let spent, state = Set.minElement queue
        queue <- Set.remove (spent, state) queue

        match seen.TryGetValue state with
        | true, previous when previous <= spent -> ()
        | _ ->
            seen[state] <- spent

            if state.Boss <= 0 then
                answer <- Some spent
            else
                let player =
                    { state with
                        Hp = state.Hp - (if hard then 1 else 0) }

                if player.Hp > 0 then
                    let s = effects player

                    if s.Boss <= 0 then
                        answer <- Some spent
                    else
                        for spell, cost in [ 0, 53; 1, 73; 2, 113; 3, 173; 4, 229 ] do
                            if
                                s.Mana >= cost
                                && not (
                                    spell = 2 && s.Shield > 0
                                    || spell = 3 && s.Poison > 0
                                    || spell = 4 && s.Recharge > 0
                                )
                            then
                                let cast =
                                    { s with
                                        Hp = s.Hp + (if spell = 1 then 2 else 0)
                                        Mana = s.Mana - cost
                                        Boss =
                                            s.Boss
                                            - (if spell = 0 then 4
                                               elif spell = 1 then 2
                                               else 0)
                                        Shield = if spell = 2 then 6 else s.Shield
                                        Poison = if spell = 3 then 6 else s.Poison
                                        Recharge = if spell = 4 then 5 else s.Recharge }

                                let next =
                                    if cast.Boss <= 0 then
                                        cast
                                    else
                                        let tick = effects cast

                                        if tick.Boss <= 0 then
                                            tick
                                        else
                                            { tick with
                                                Hp = tick.Hp - max 1 (damage - (if tick.Shield > 0 then 7 else 0)) }
                                // Only settle a generated win when it is cheapest in the queue.
                                if next.Hp > 0 then
                                    queue <- Set.add (spent + cost, next) queue

    Option.defaultValue -1 answer

let solve (source: string) hard =
    let stats =
        source.Split('\n', StringSplitOptions.RemoveEmptyEntries)
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let parts = line.Split(':')

            if parts.Length <> 2 then
                failwith "Invalid boss stat"

            parts[0].Trim(), int (parts[1].Trim()))
        |> Map.ofArray

    let hp, damage = stats["Hit Points"], stats["Damage"]

    if hp <= 0 || damage < 0 then
        failwith "Invalid boss stats"

    leastMana hp damage hard 50 500

assert
    (effects
        { Hp = 10
          Mana = 0
          Boss = 9
          Shield = 1
          Poison = 1
          Recharge = 1 } = { Hp = 10
                             Mana = 101
                             Boss = 6
                             Shield = 0
                             Poison = 0
                             Recharge = 0 })

assert (leastMana 13 8 false 10 250 = 226)
assert (leastMana 14 8 false 10 250 = 641)
assert (leastMana 4 100 false 1 53 = 53)
assert (leastMana 1 8 true 1 500 = -1)
assert (solve "Hit Points: 55\nDamage: 8\n" false = 953)
assert (solve "Hit Points: 55\nDamage: 8\n" true = 1289)
printfn "F#: %d" (solve (File.ReadAllText("../input.txt")) false)
