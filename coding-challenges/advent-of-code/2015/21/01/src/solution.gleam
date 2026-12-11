import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn wins(hp: Int, damage: Int, armour: Int, boss: #(Int, Int, Int)) -> Bool {
  let #(boss_hp, boss_damage, boss_armour) = boss
  let hit = int.max(1, damage - boss_armour)
  let boss_hit = int.max(1, boss_damage - armour)
  { boss_hp + hit - 1 } / hit <= { hp + boss_hit - 1 } / boss_hit
}

fn solve(source: String, losing: Bool) -> Int {
  let stats =
    source
    |> string.split("\n")
    |> list.filter_map(fn(line) {
      case string.split(string.trim(line), ":") {
        [key, value] -> {
          let assert Ok(number) = int.parse(string.trim(value))
          Ok(#(key, number))
        }
        [""] -> Error(Nil)
        _ -> panic as "Invalid boss stat"
      }
    })
    |> dict.from_list
  let assert Ok(hp) = dict.get(stats, "Hit Points")
  let assert Ok(damage) = dict.get(stats, "Damage")
  let assert Ok(armour) = dict.get(stats, "Armor")
  let assert True = hp > 0 && damage >= 0 && armour >= 0
  let boss = #(hp, damage, armour)
  let weapons = [#(8, 4, 0), #(10, 5, 0), #(25, 6, 0), #(40, 7, 0), #(74, 8, 0)]
  let suits = [
    #(0, 0, 0),
    #(13, 0, 1),
    #(31, 0, 2),
    #(53, 0, 3),
    #(75, 0, 4),
    #(102, 0, 5),
  ]
  let rings = [
    #(25, 1, 0),
    #(50, 2, 0),
    #(100, 3, 0),
    #(20, 0, 1),
    #(40, 0, 2),
    #(80, 0, 3),
  ]
  let indexed = list.index_map(rings, fn(ring, index) { #(index, ring) })
  let pairs =
    list.flat_map(indexed, fn(first) {
      list.filter_map(indexed, fn(second) {
        let #(i, #(c, d, a)) = first
        let #(j, #(cc, dd, aa)) = second
        case i < j {
          True -> Ok(#(c + cc, d + dd, a + aa))
          False -> Error(Nil)
        }
      })
    })
  let choices = list.append([#(0, 0, 0), ..rings], pairs)
  let assert 22 = list.length(choices)
  let costs =
    list.flat_map(weapons, fn(w) {
      list.flat_map(suits, fn(s) {
        list.filter_map(choices, fn(r) {
          let #(wc, wd, wa) = w
          let #(sc, sd, sa) = s
          let #(rc, rd, ra) = r
          case wins(100, wd + sd + rd, wa + sa + ra, boss) != losing {
            True -> Ok(wc + sc + rc)
            False -> Error(Nil)
          }
        })
      })
    })
  let assert [first, ..rest] = costs
  list.fold(rest, first, fn(best, cost) {
    case losing {
      True -> int.max(best, cost)
      False -> int.min(best, cost)
    }
  })
}

pub fn main() {
  let assert True = wins(8, 5, 5, #(12, 7, 2))
  let assert True = wins(100, 1, 100, #(100, 1, 100))
  let assert False = wins(100, 1, 100, #(101, 1, 100))
  let assert 78 = solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", False)
  let assert 148 = solve("Hit Points: 104\nDamage: 8\nArmor: 1\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
