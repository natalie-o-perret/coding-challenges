open System
open System.IO

let wins hp damage armour (bossHp, bossDamage, bossArmour) =
    let hit = max 1 (damage - bossArmour)
    let bossHit = max 1 (bossDamage - armour)
    (bossHp + hit - 1) / hit <= (hp + bossHit - 1) / bossHit

let solve (source: string) losing =
    let stats =
        source.Split('\n', StringSplitOptions.RemoveEmptyEntries)
        |> Array.filter (String.IsNullOrWhiteSpace >> not)
        |> Array.map (fun line ->
            let fields = line.Split(':')

            if fields.Length <> 2 then
                failwith "Invalid boss stat"

            fields[0].Trim(), int (fields[1].Trim()))
        |> Map.ofArray

    let boss = stats["Hit Points"], stats["Damage"], stats["Armor"]
    let hp, damage, armour = boss

    if hp <= 0 || damage < 0 || armour < 0 then
        failwith "Invalid boss stats"

    let weapons = [ 8, 4, 0; 10, 5, 0; 25, 6, 0; 40, 7, 0; 74, 8, 0 ]
    let suits = [ 0, 0, 0; 13, 0, 1; 31, 0, 2; 53, 0, 3; 75, 0, 4; 102, 0, 5 ]

    let rings =
        [| 0, 0, 0; 25, 1, 0; 50, 2, 0; 100, 3, 0; 20, 0, 1; 40, 0, 2; 80, 0, 3 |]

    let costs =
        [ for wc, wd, wa in weapons do
              for ac, ad, aa in suits do
                  for i in 0..6 do
                      for j in (if i = 0 then 0 else i + 1) .. 6 do
                          let rc, rd, ra = rings[i]
                          let sc, sd, sa = rings[j]

                          if wins 100 (wd + ad + rd + sd) (wa + aa + ra + sa) boss <> losing then
                              yield wc + ac + rc + sc ]

    if losing then List.max costs else List.min costs

assert (wins 8 5 5 (12, 7, 2))
assert (wins 100 1 100 (100, 1, 100))
assert (not (wins 100 1 100 (101, 1, 100)))
assert (solve "Hit Points: 104\nDamage: 8\nArmor: 1\n" false = 78)
assert (solve "Hit Points: 104\nDamage: 8\nArmor: 1\n" true = 148)
printfn "F#: %d" (solve (File.ReadAllText("../input.txt")) false)
