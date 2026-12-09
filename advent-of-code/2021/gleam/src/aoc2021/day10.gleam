import aoc2021/util as u
import gleam/int
import gleam/list
import gleam/string

fn scan(chars: List(String), stack: List(String)) -> #(String, List(String)) {
  case chars {
    [] -> #("", stack)
    [c, ..rest] -> {
      let close = case c {
        "(" -> ")"
        "[" -> "]"
        "{" -> "}"
        "<" -> ">"
        _ -> ""
      }
      case close {
        "" -> {
          let assert True = list.contains([")", "]", "}", ">"], c)
          case stack {
            [expected, ..tail] if expected == c -> scan(rest, tail)
            _ -> #(c, [])
          }
        }
        _ -> scan(rest, [close, ..stack])
      }
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let results =
    u.lines(text) |> list.map(fn(line) { scan(string.to_graphemes(line), []) })
  case part {
    1 ->
      list.map(results, fn(r) {
        case r.0 {
          ")" -> 3
          "]" -> 57
          "}" -> 1197
          ">" -> 25_137
          _ -> 0
        }
      })
      |> int.sum
    _ -> {
      let scores =
        list.filter(results, fn(r) { r.0 == "" && r.1 != [] })
        |> list.map(fn(r) {
          list.fold(r.1, 0, fn(n, c) {
            n
            * 5
            + case c {
              ")" -> 1
              "]" -> 2
              "}" -> 3
              ">" -> 4
              _ -> panic
            }
          })
        })
        |> list.sort(int.compare)
      let assert True = list.length(scores) % 2 == 1
      u.at(scores, list.length(scores) / 2)
    }
  }
}

pub fn check() {
  let assert 57 = solve("(]", 1)
  let assert 11 = solve("([", 2)
}
