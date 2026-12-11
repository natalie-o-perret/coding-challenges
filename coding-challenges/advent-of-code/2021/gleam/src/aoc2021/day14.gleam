import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

fn grow(
  pairs: Dict(#(String, String), Int),
  rules: Dict(#(String, String), String),
  last: String,
  steps: Int,
) -> Int {
  case steps {
    0 -> {
      let counts =
        dict.fold(pairs, dict.from_list([#(last, 1)]), fn(m, pair, n) {
          u.add(m, pair.0, n)
        })
        |> dict.values
        |> list.sort(int.compare)
      u.at(list.reverse(counts), 0) - u.at(counts, 0)
    }
    _ -> {
      let next =
        dict.fold(pairs, dict.new(), fn(m, pair, n) {
          case dict.get(rules, pair) {
            Error(_) -> u.add(m, pair, n)
            Ok(c) -> m |> u.add(#(pair.0, c), n) |> u.add(#(c, pair.1), n)
          }
        })
      grow(next, rules, last, steps - 1)
    }
  }
}

pub fn solve(text: String, steps: Int) -> Int {
  let assert [template, block] = u.blocks(text)
  let assert True = u.matches(template, "[A-Z]+")
  let chars = string.to_graphemes(template)
  let pairs = list.window_by_2(chars) |> u.frequencies
  let rules =
    u.lines(block)
    |> list.map(fn(line) {
      let assert True = u.matches(line, "[A-Z][A-Z] -> [A-Z]")
      let assert [a, b, " ", "-", ">", " ", c] = string.to_graphemes(line)
      #(#(a, b), c)
    })
    |> dict.from_list
  grow(pairs, rules, u.at(list.reverse(chars), 0), steps)
}

pub fn check() {
  let assert 0 = solve("AB\n\nAB -> C", 40)
  let assert 0 = solve("A\n\nAA -> B", 10)
  let assert 1024 = solve("AAB\r\n\r\nAA -> A\r\n", 10)
  let assert 1_099_511_627_776 = solve("AAB\r\n\r\nAA -> A\r\n", 40)
}
