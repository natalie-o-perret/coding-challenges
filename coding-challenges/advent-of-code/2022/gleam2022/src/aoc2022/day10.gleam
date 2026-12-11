import aoc2022/util as u
import gleam/int
import gleam/list
import gleam/string

pub fn solve(s: String, part: Int) -> String {
  let #(_, reversed) =
    list.fold(u.lines(s), #(1, []), fn(state, line) {
      let #(x, cycles) = state
      case string.split(line, " ") {
        ["noop"] -> #(x, [x, ..cycles])
        ["addx", n] -> #(x + u.number(n), [x, x, ..cycles])
        _ -> panic as "Invalid instruction"
      }
    })
  let cycles = list.reverse(reversed)
  case part {
    1 ->
      [20, 60, 100, 140, 180, 220]
      |> list.filter(fn(c) { c <= list.length(cycles) })
      |> list.map(fn(c) { c * u.at(cycles, c - 1) })
      |> u.sum
      |> int.to_string
    _ ->
      cycles
      |> list.index_map(fn(x, i) {
        case int.absolute_value(i % 40 - x) <= 1 {
          True -> "#"
          False -> "."
        }
      })
      |> u.chunks(40)
      |> list.map(string.join(_, ""))
      |> string.join("\n")
  }
}

pub fn self_test(part: Int) {
  let assert True =
    solve("addx 2\nnoop\naddx -1\nnoop", part)
    == case part {
      1 -> "0"
      _ -> "#####."
    }
  let row = "###" <> string.repeat(".", 37)
  let assert True =
    solve(string.join(list.repeat("noop", 80), "\n"), 2) == row <> "\n" <> row
  Nil
}
