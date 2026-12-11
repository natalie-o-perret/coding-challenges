import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

type State {
  State(hp: Int, mana: Int, boss: Int, shield: Int, poison: Int, recharge: Int)
}

type Node {
  Node(spent: Int, state: State)
}

fn effects(s: State) -> State {
  State(
    ..s,
    mana: s.mana
      + case s.recharge > 0 {
        True -> 101
        False -> 0
      },
    boss: s.boss
      - case s.poison > 0 {
        True -> 3
        False -> 0
      },
    shield: int.max(0, s.shield - 1),
    poison: int.max(0, s.poison - 1),
    recharge: int.max(0, s.recharge - 1),
  )
}

fn insert(queue: List(Node), node: Node) -> List(Node) {
  case queue {
    [] -> [node]
    [first, ..] if node.spent <= first.spent -> [node, ..queue]
    [first, ..rest] -> [first, ..insert(rest, node)]
  }
}

fn successors(s: State, spent: Int, damage: Int) -> List(Node) {
  [#(0, 53), #(1, 73), #(2, 113), #(3, 173), #(4, 229)]
  |> list.filter_map(fn(spell) {
    let #(id, cost) = spell
    case
      s.mana < cost
      || id == 2
      && s.shield > 0
      || id == 3
      && s.poison > 0
      || id == 4
      && s.recharge > 0
    {
      True -> Error(Nil)
      False -> {
        let cast =
          State(
            hp: s.hp
              + case id == 1 {
              True -> 2
              False -> 0
            },
            mana: s.mana - cost,
            boss: s.boss
              - case id {
              0 -> 4
              1 -> 2
              _ -> 0
            },
            shield: case id == 2 {
              True -> 6
              False -> s.shield
            },
            poison: case id == 3 {
              True -> 6
              False -> s.poison
            },
            recharge: case id == 4 {
              True -> 5
              False -> s.recharge
            },
          )
        let tick = case cast.boss > 0 {
          True -> effects(cast)
          False -> cast
        }
        let next = case tick.boss > 0 {
          True ->
            State(
              ..tick,
              hp: tick.hp
                - int.max(
                  1,
                  damage
                    - case tick.shield > 0 {
                    True -> 7
                    False -> 0
                  },
                ),
            )
          False -> tick
        }
        case next.hp > 0 {
          True -> Ok(Node(spent + cost, next))
          False -> Error(Nil)
        }
      }
    }
  })
}

fn search(
  queue: List(Node),
  seen: Dict(State, Int),
  damage: Int,
  hard: Bool,
) -> Int {
  case queue {
    [] -> -1
    [Node(spent, state), ..rest] -> {
      case dict.get(seen, state) {
        Ok(previous) if previous <= spent -> search(rest, seen, damage, hard)
        _ -> {
          let seen = dict.insert(seen, state, spent)
          let hp =
            state.hp
            - case hard {
              True -> 1
              False -> 0
            }
          case state.boss <= 0, hp <= 0 {
            True, _ -> spent
            _, True -> search(rest, seen, damage, hard)
            _, _ -> {
              let tick = effects(State(..state, hp: hp))
              case tick.boss <= 0 {
                True -> spent
                False -> {
                  // Generated wins still compete with cheaper queued paths.
                  let queue =
                    list.fold(successors(tick, spent, damage), rest, insert)
                  search(queue, seen, damage, hard)
                }
              }
            }
          }
        }
      }
    }
  }
}

fn least_mana(boss: Int, damage: Int, hard: Bool, hp: Int, mana: Int) -> Int {
  search([Node(0, State(hp, mana, boss, 0, 0, 0))], dict.new(), damage, hard)
}

fn solve(source: String, hard: Bool) -> Int {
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
  let assert True = hp > 0 && damage >= 0
  least_mana(hp, damage, hard, 50, 500)
}

pub fn main() {
  let assert State(10, 101, 6, 0, 0, 0) = effects(State(10, 0, 9, 1, 1, 1))
  let assert 226 = least_mana(13, 8, False, 10, 250)
  let assert 641 = least_mana(14, 8, False, 10, 250)
  let assert 53 = least_mana(4, 100, False, 1, 53)
  let assert -1 = least_mana(1, 8, True, 1, 500)
  let assert 953 = solve("Hit Points: 55\nDamage: 8\n", False)
  let assert 1289 = solve("Hit Points: 55\nDamage: 8\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
