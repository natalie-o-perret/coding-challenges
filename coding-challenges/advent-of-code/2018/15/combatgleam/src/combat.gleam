import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Unit {
  Unit(id: Int, pos: Int, kind: String, hp: Int)
}

type Map {
  Map(width: Int, floors: Set(Int), units: List(Unit))
}

type Round {
  Complete(Int)
  Failed
  Next(List(Unit))
}

fn parse(source: String) -> Map {
  let rows =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(r) { string.trim_end(r) |> string.to_graphemes })
  let assert [first, ..] = rows
  let width = list.length(first)
  let height = list.length(rows)
  let assert True = width >= 3 && height >= 3
  list.index_map(rows, fn(row, y) {
    let assert True = list.length(row) == width
    list.index_map(row, fn(c, x) {
      let assert True = list.contains(["#", ".", "E", "G"], c)
      case y == 0 || y == height - 1 || x == 0 || x == width - 1 {
        True -> {
          let assert "#" = c
          Nil
        }
        False -> Nil
      }
    })
  })
  let cells = list.flatten(rows) |> list.index_map(fn(c, p) { #(p, c) })
  let floors =
    cells
    |> list.filter(fn(c) { c.1 != "#" })
    |> list.map(fn(c) { c.0 })
    |> set.from_list
  let units =
    cells
    |> list.filter(fn(c) { c.1 == "E" || c.1 == "G" })
    |> list.map(fn(c) { Unit(c.0, c.0, c.1, 200) })
  let assert False = list.is_empty(units)
  Map(width, floors, units)
}

fn neighbours(p: Int, w: Int) -> List(Int) {
  [p - w, p - 1, p + 1, p + w]
}

fn bfs(
  front: List(Int),
  back: List(Int),
  paths: Dict(Int, #(Int, Int)),
  map: Map,
  occupied: Set(Int),
) -> Dict(Int, #(Int, Int)) {
  case front {
    [] ->
      case back {
        [] -> paths
        _ -> bfs(list.reverse(back), [], paths, map, occupied)
      }
    [p, ..rest] -> {
      let assert Ok(#(distance, first)) = dict.get(paths, p)
      let #(back, paths) =
        list.fold(neighbours(p, map.width), #(back, paths), fn(state, n) {
          let #(back, paths) = state
          case
            set.contains(map.floors, n)
            && !set.contains(occupied, n)
            && !dict.has_key(paths, n)
          {
            False -> state
            True -> {
              let step = case distance == 0 {
                True -> n
                False -> first
              }
              #([n, ..back], dict.insert(paths, n, #(distance + 1, step)))
            }
          }
        })
      bfs(rest, back, paths, map, occupied)
    }
  }
}

fn move(unit: Unit, units: List(Unit), enemies: List(Unit), map: Map) -> Unit {
  let occupied =
    units
    |> list.filter(fn(u) { u.hp > 0 && u.id != unit.id })
    |> list.map(fn(u) { u.pos })
    |> set.from_list
  let targets =
    enemies
    |> list.flat_map(fn(u) { neighbours(u.pos, map.width) })
    |> list.filter(fn(p) {
      set.contains(map.floors, p) && !set.contains(occupied, p)
    })
    |> set.from_list
    |> set.to_list
  let paths =
    bfs(
      [unit.pos],
      [],
      dict.from_list([#(unit.pos, #(0, unit.pos))]),
      map,
      occupied,
    )
  let reachable =
    targets
    |> list.filter_map(fn(p) {
      use path <- result.map(dict.get(paths, p))
      #(path.0, p, path.1)
    })
    |> list.sort(fn(a, b) {
      case int.compare(a.0, b.0) {
        order.Eq -> int.compare(a.1, b.1)
        other -> other
      }
    })
  case reachable {
    [] -> unit
    [target, ..] -> Unit(..unit, pos: target.2)
  }
}

fn adjacent(unit: Unit, enemies: List(Unit), width: Int) -> List(Unit) {
  list.filter(enemies, fn(e) {
    list.contains(neighbours(unit.pos, width), e.pos)
  })
}

fn play_round(
  order: List(Unit),
  units: List(Unit),
  map: Map,
  power: Int,
  protect: Bool,
  rounds: Int,
) -> Round {
  case order {
    [] -> Next(units)
    [old, ..rest] -> {
      let assert Ok(unit) = list.find(units, fn(u) { u.id == old.id })
      case unit.hp <= 0 {
        True -> play_round(rest, units, map, power, protect, rounds)
        False -> {
          let enemies =
            list.filter(units, fn(u) { u.hp > 0 && u.kind != unit.kind })
          case enemies {
            [] ->
              Complete(
                rounds * list.fold(units, 0, fn(n, u) { n + int.max(0, u.hp) }),
              )
            _ -> {
              let unit = case adjacent(unit, enemies, map.width) {
                [] -> move(unit, units, enemies, map)
                _ -> unit
              }
              let units =
                list.map(units, fn(u) {
                  case u.id == unit.id {
                    True -> unit
                    False -> u
                  }
                })
              let victims =
                adjacent(unit, enemies, map.width)
                |> list.sort(fn(a, b) {
                  case int.compare(a.hp, b.hp) {
                    order.Eq -> int.compare(a.pos, b.pos)
                    other -> other
                  }
                })
              case victims {
                [] -> play_round(rest, units, map, power, protect, rounds)
                [victim, ..] -> {
                  let damage = case unit.kind {
                    "E" -> power
                    _ -> 3
                  }
                  let victim = Unit(..victim, hp: victim.hp - damage)
                  case protect && victim.kind == "E" && victim.hp <= 0 {
                    True -> Failed
                    False -> {
                      let units =
                        list.map(units, fn(u) {
                          case u.id == victim.id {
                            True -> victim
                            False -> u
                          }
                        })
                      play_round(rest, units, map, power, protect, rounds)
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}

fn rounds(
  map: Map,
  units: List(Unit),
  power: Int,
  protect: Bool,
  count: Int,
  seen: Set(List(#(Int, Int))),
) -> Result(Int, Nil) {
  let state = list.map(units, fn(u) { #(u.pos, u.hp) })
  case set.contains(seen, state) {
    True -> Error(Nil)
    False -> {
      let order = list.sort(units, fn(a, b) { int.compare(a.pos, b.pos) })
      case play_round(order, units, map, power, protect, count) {
        Complete(answer) -> Ok(answer)
        Failed -> Error(Nil)
        Next(units) ->
          rounds(map, units, power, protect, count + 1, set.insert(seen, state))
      }
    }
  }
}

fn battle(map: Map, power: Int, protect: Bool) -> Result(Int, Nil) {
  rounds(map, map.units, power, protect, 0, set.new())
}

fn search(map: Map, power: Int) -> Int {
  // Above 200 every elf attack already kills in one hit.
  let assert True = power <= 200
    as "No casualty-free elf victory (stalemate or unavoidable death)"
  case battle(map, power, True) {
    Ok(answer) -> answer
    Error(_) -> search(map, power + 1)
  }
}

pub fn solve(source: String, part2: Bool) -> Int {
  let map = parse(source)
  case part2 {
    False -> {
      let assert Ok(answer) = battle(map, 3, False) as "Stalemate"
      answer
    }
    True -> {
      let assert True = list.any(map.units, fn(u) { u.kind == "E" })
        as "No elves"
      search(map, 3)
    }
  }
}

pub fn check() {
  let sample = "#######\n#.G...#\n#...EG#\n#.#.#G#\n#..G#E#\n#.....#\n#######"
  let assert 27_730 = solve(sample, False)
  let assert 4988 = solve(sample, True)
  let assert 134 = solve("#####\n#EG.#\n#####", False)
  let assert 134 = solve("#####\n#EG.#\n#####", True)
  let assert Error(Nil) = battle(parse("#####\n#E#G#\n#####"), 3, False)
}
