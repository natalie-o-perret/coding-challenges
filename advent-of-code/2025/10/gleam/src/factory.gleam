import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

const sample = "[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}\n[...#.] (0,2,3,4) (2,3) (0,4) (0,1,2) (1,2,3,4) {7,5,12,7,2}\n[.###.#] (0,1,2,3,4) (0,3,4) (0,1,2,4,5) (1,2) {10,11,11,5,10,5}"

type Machine {
  Machine(lights: List(Int), buttons: List(List(Int)), target: List(Int))
}

type Groups =
  Dict(List(Int), List(#(List(Int), Int)))

fn body(s: String, left: String, right: String) -> String {
  let assert True =
    string.length(s) >= 3
    && string.starts_with(s, left)
    && string.ends_with(s, right)
  string.slice(s, 1, string.length(s) - 2)
}

fn numbers(s: String) -> List(Int) {
  string.split(s, ",")
  |> list.map(fn(s) {
    let assert True =
      s != ""
      && list.all(string.to_graphemes(s), fn(c) {
        list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
      })
    let assert Ok(v) = int.parse(s)
    v
  })
}

fn parse(line: String) -> Machine {
  let tokens =
    line
    |> string.replace("\t", " ")
    |> string.trim
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
  let assert [diagram, ..rest] = tokens
  let assert True = list.length(rest) >= 2 && list.length(rest) <= 21
  let lights =
    body(diagram, "[", "]")
    |> string.to_graphemes
    |> list.map(fn(c) {
      case c {
        "." -> 0
        "#" -> 1
        _ -> panic as "invalid light"
      }
    })
  let n = list.length(lights)
  let assert True = n <= 60
  let assert [raw_target, ..raw_buttons] = list.reverse(rest)
  let target = numbers(body(raw_target, "{", "}"))
  let assert True =
    list.length(target) == n && list.all(target, fn(v) { v <= 1_000_000_000 })
  let buttons =
    list.map(raw_buttons, fn(raw) {
      let indexes = numbers(body(raw, "(", ")"))
      let assert True =
        list.length(list.unique(indexes)) == list.length(indexes)
        && list.all(indexes, fn(i) { i < n })
      list.index_map(lights, fn(_, i) {
        case list.contains(indexes, i) {
          True -> 1
          False -> 0
        }
      })
    })
  Machine(lights, buttons, target)
}

fn parity(state: List(Int)) -> List(Int) {
  list.map(state, fn(v) { v % 2 })
}

fn search(
  goal: List(Int),
  groups: Groups,
  memo: Dict(List(Int), Int),
) -> #(Int, Dict(List(Int), Int)) {
  case list.all(goal, fn(v) { v == 0 }) {
    True -> #(0, memo)
    False ->
      case dict.get(memo, goal) {
        Ok(v) -> #(v, memo)
        Error(_) -> {
          let options = dict.get(groups, parity(goal)) |> result.unwrap([])
          let #(best, memo) =
            list.fold(options, #(-1, memo), fn(acc, option) {
              let #(best, memo) = acc
              let #(state, cost) = option
              case
                list.all(list.zip(state, goal), fn(pair) { pair.0 <= pair.1 })
              {
                False -> acc
                True -> {
                  let next = list.map2(goal, state, fn(t, s) { { t - s } / 2 })
                  let #(rest, memo) = search(next, groups, memo)
                  let candidate = cost + 2 * rest
                  case rest >= 0 && { best < 0 || candidate < best } {
                    True -> #(candidate, memo)
                    False -> #(best, memo)
                  }
                }
              }
            })
          #(best, dict.insert(memo, goal, best))
        }
      }
  }
}

fn minimum(machine: Machine, joltage: Bool) -> Int {
  // shortcut: subsets are exponential in buttons, use another exact search above 20.
  let zero = list.map(machine.lights, fn(_) { 0 })
  let states =
    list.fold(machine.buttons, dict.from_list([#(zero, 0)]), fn(states, button) {
      dict.fold(states, states, fn(next, state, cost) {
        let state = list.map2(state, button, fn(a, b) { a + b })
        let old = dict.get(next, state) |> result.unwrap(cost + 1)
        dict.insert(next, state, int.min(old, cost + 1))
      })
    })
  let groups =
    dict.fold(states, dict.new(), fn(groups, state, cost) {
      let p = parity(state)
      let old = dict.get(groups, p) |> result.unwrap([])
      dict.insert(groups, p, [#(state, cost), ..old])
    })
  case joltage {
    True -> search(machine.target, groups, dict.new()).0
    False -> {
      let options = dict.get(groups, machine.lights) |> result.unwrap([])
      list.fold(options, -1, fn(best, option) {
        case best < 0 || option.1 < best {
          True -> option.1
          False -> best
        }
      })
    }
  }
}

pub fn solve(source: String, joltage: Bool) -> Int {
  let lines = source |> string.trim |> string.split("\n")
  let assert True = list.length(lines) <= 10_000
  list.fold(lines, 0, fn(total, line) {
    let answer = minimum(parse(line), joltage)
    let assert True = answer >= 0
    total + answer
  })
}

pub fn self_test() {
  let assert 7 = solve(sample, False)
  let assert 33 = solve(sample, True)
  let assert 1_000_000_000 =
    solve("[##] (0) (1) (0,1) {1000000000,1000000000}", True)
  let assert 0 = solve("[.] (0) (0) {0}", True)
  let assert -1 = minimum(parse("[##] (0,1) {1,2}"), True)
  let assert -1 = minimum(parse("[.#] (0) {0,0}"), False)
  let assert 7 = solve("[#] (0) (0) (0) {7}", True)
  Nil
}
