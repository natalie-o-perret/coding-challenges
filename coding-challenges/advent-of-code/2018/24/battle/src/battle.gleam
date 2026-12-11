import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/string

pub type Group {
  Group(
    id: Int,
    team: Int,
    units: Int,
    hp: Int,
    attack: Int,
    kind: String,
    initiative: Int,
    weak: List(String),
    immune: List(String),
  )
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  let assert True = n > 0
  n
}

fn group(line: String, team: Int, id: Int) -> Group {
  let assert True = team >= 0
  let assert [units, rest] = string.split(line, " units each with ")
  let assert [hp, rest] = string.split(rest, " hit points")
  let #(traits, rest) = case string.starts_with(rest, " (") {
    True -> {
      let assert [traits, rest] = string.split(string.drop_start(rest, 2), ")")
      #(traits, rest)
    }
    False -> #("", rest)
  }
  let assert True = string.starts_with(rest, " with an attack that does ")
  let assert [attack, kind, "damage", "at", "initiative", initiative] =
    string.split(string.drop_start(rest, 26), " ")
  let #(weak, immune) =
    string.split(traits, "; ")
    |> list.fold(#([], []), fn(acc, trait) {
      case trait {
        "" -> acc
        _ ->
          case string.starts_with(trait, "weak to ") {
            True -> #(
              list.append(
                acc.0,
                string.split(string.drop_start(trait, 8), ", "),
              ),
              acc.1,
            )
            False -> {
              let assert True = string.starts_with(trait, "immune to ")
              #(
                acc.0,
                list.append(
                  acc.1,
                  string.split(string.drop_start(trait, 10), ", "),
                ),
              )
            }
          }
      }
    })
  let assert False = list.any(weak, fn(k) { list.contains(immune, k) })
  Group(
    id,
    team,
    number(units),
    number(hp),
    number(attack),
    kind,
    number(initiative),
    weak,
    immune,
  )
}

pub fn parse(source: String) -> List(Group) {
  let #(_, groups) =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.fold(#(-1, []), fn(acc, line) {
      case line {
        "" -> acc
        "Immune System:" -> #(0, acc.1)
        "Infection:" -> #(1, acc.1)
        _ -> {
          let g = group(line, acc.0, list.length(acc.1))
          let assert False =
            list.any(acc.1, fn(h: Group) { h.initiative == g.initiative })
          #(acc.0, [g, ..acc.1])
        }
      }
    })
  let assert True = list.any(groups, fn(g) { g.team == 0 })
  let assert True = list.any(groups, fn(g) { g.team == 1 })
  groups
}

fn power(g: Group, boost: Int) -> Int {
  g.units
  * {
    g.attack
    + case g.team {
      0 -> boost
      _ -> 0
    }
  }
}

fn damage(a: Group, b: Group, boost: Int) -> Int {
  case list.contains(b.immune, a.kind) {
    True -> 0
    False ->
      power(a, boost)
      * case list.contains(b.weak, a.kind) {
        True -> 2
        False -> 1
      }
  }
}

fn compare(a: Group, b: Group, boost: Int) -> order.Order {
  case int.compare(power(b, boost), power(a, boost)) {
    order.Eq -> int.compare(b.initiative, a.initiative)
    other -> other
  }
}

fn target_compare(
  a: Group,
  b: Group,
  attacker: Group,
  boost: Int,
) -> order.Order {
  case int.compare(damage(attacker, b, boost), damage(attacker, a, boost)) {
    order.Eq -> compare(a, b, boost)
    other -> other
  }
}

pub fn fight(groups: List(Group), boost: Int) -> #(Int, Int) {
  let groups = list.filter(groups, fn(g) { g.units > 0 })
  let assert [first, ..] = groups
  let total = groups |> list.fold(0, fn(n, g) { n + g.units })
  case list.all(groups, fn(g) { g.team == first.team }) {
    True -> #(first.team, total)
    False -> {
      let #(targets, _) =
        groups
        |> list.sort(fn(a, b) { compare(a, b, boost) })
        |> list.fold(#(dict.new(), []), fn(acc, a) {
          let candidates =
            groups
            |> list.filter(fn(b) {
              b.team != a.team
              && !list.contains(acc.1, b.id)
              && damage(a, b, boost) > 0
            })
            |> list.sort(fn(b, c) { target_compare(b, c, a, boost) })
          case candidates {
            [] -> acc
            [b, ..] -> #(dict.insert(acc.0, a.id, b.id), [b.id, ..acc.1])
          }
        })
      let initial = groups |> list.map(fn(g) { #(g.id, g) }) |> dict.from_list
      let #(updated, killed) =
        groups
        |> list.sort(fn(a, b) { int.compare(b.initiative, a.initiative) })
        |> list.fold(#(initial, 0), fn(acc, g) {
          case dict.get(targets, g.id) {
            Error(_) -> acc
            Ok(id) -> {
              let assert Ok(a) = dict.get(acc.0, g.id)
              let assert Ok(b) = dict.get(acc.0, id)
              let loss = int.min(b.units, damage(a, b, boost) / b.hp)
              #(
                dict.insert(acc.0, id, Group(..b, units: b.units - loss)),
                acc.1 + loss,
              )
            }
          }
        })
      case killed {
        0 -> #(-1, total)
        _ -> fight(dict.values(updated), boost)
      }
    }
  }
}

fn boost_search(groups: List(Group), boost: Int, bound: Int) -> Int {
  let assert True = boost <= bound
  let #(winner, n) = fight(groups, boost)
  case winner {
    0 -> n
    _ -> boost_search(groups, boost + 1, bound)
  }
}

pub fn minimum_winning_boost(groups: List(Group)) -> Int {
  // The bound fixes all possible power orderings and makes immune hits kill whole groups.
  let units = list.fold(groups, 0, fn(n, g) { int.max(n, g.units) })
  let attack = list.fold(groups, 0, fn(n, g) { int.max(n, g.attack) })
  let hp =
    list.fold(groups, 0, fn(n, g) {
      case g.team {
        1 -> int.max(n, g.units * g.hp)
        _ -> n
      }
    })
  boost_search(groups, 0, 1 + int.max(units * attack, hp))
}

pub fn check() {
  let groups =
    parse(
      "Immune System:\n10 units each with 17 hit points (weak to cold) with an attack that does 5 cold damage at initiative 6\n7 units each with 30 hit points (weak to slashing) with an attack that does 13 fire damage at initiative 4\n2 units each with 52 hit points with an attack that does 11 slashing damage at initiative 2\nInfection:\n13 units each with 38 hit points with an attack that does 12 fire damage at initiative 5\n3 units each with 11 hit points with an attack that does 13 slashing damage at initiative 3\n9 units each with 37 hit points (weak to fire) with an attack that does 3 cold damage at initiative 1",
    )
  let assert 16 = fight(groups, 0).1
  let assert #(0, 5) = fight(groups, 11)
  let assert -1 = fight(groups, 14).0
  let assert 5 = minimum_winning_boost(groups)
  let win =
    "Immune System:\n1 units each with 10 hit points with an attack that does 10 fire damage at initiative 2\nInfection:\n1 units each with 10 hit points with an attack that does 1 cold damage at initiative 1"
  let assert #(0, 1) = fight(parse(win), 0)
  let assert 1 = minimum_winning_boost(parse(win))
  let assert #(-1, 2) =
    fight(parse(string.replace(win, "10 fire", "1 fire")), 0)
}
