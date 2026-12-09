import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

fn at(s: List(String), i: Int) -> String {
  let assert True = i >= 0 && i < list.length(s)
  let assert Ok(c) = list.first(list.drop(s, i))
  c
}

fn index(s: List(String), text: String) -> Int {
  let assert Ok(i) = int.parse(text)
  let assert True = i >= 0 && i < list.length(s)
  i
}

fn rotate(s: List(String), n: Int) -> List(String) {
  let width = list.length(s)
  let n = { n % width + width } % width
  list.append(list.drop(s, width - n), list.take(s, width - n))
}

fn apply(
  s: List(String),
  line: String,
  inverse: Bool,
) -> Result(List(String), String) {
  let t = string.split(line, " ") |> list.filter(fn(t) { t != "" })
  case t {
    ["swap", "position", a, "with", "position", b] -> {
      let a = index(s, a)
      let b = index(s, b)
      Ok(
        list.index_map(s, fn(c, i) {
          case i == a, i == b {
            True, _ -> at(s, b)
            _, True -> at(s, a)
            _, _ -> c
          }
        }),
      )
    }
    ["swap", "letter", a, "with", "letter", b] -> {
      let assert True = list.contains(s, a) && list.contains(s, b)
      Ok(
        list.map(s, fn(c) {
          case c == a, c == b {
            True, _ -> b
            _, True -> a
            _, _ -> c
          }
        }),
      )
    }
    ["rotate", direction, n, unit]
      if { direction == "left" || direction == "right" }
      && { unit == "step" || unit == "steps" }
    -> {
      let assert Ok(n) = int.parse(n)
      let assert True = n >= 0
      let n =
        n
        * case direction {
          "left" -> -1
          _ -> 1
        }
        * case inverse {
          True -> -1
          False -> 1
        }
      Ok(rotate(s, n))
    }
    ["rotate", "based", "on", "position", "of", "letter", c] -> {
      let assert True = list.contains(s, c)
      case inverse {
        True -> {
          let candidates =
            list.index_map(s, fn(_, i) { rotate(s, i) })
            |> list.filter(fn(p) { apply(p, line, False) == Ok(s) })
            |> list.unique
          case candidates {
            [p] -> Ok(p)
            _ -> Error("Ambiguous or impossible rotate inversion")
          }
        }
        False -> {
          let assert Ok(#(_, i)) =
            list.index_map(s, fn(c, i) { #(c, i) })
            |> list.find(fn(pair) { pair.0 == c })
          Ok(rotate(
            s,
            1
              + i
              + case i >= 4 {
              True -> 1
              False -> 0
            },
          ))
        }
      }
    }
    ["reverse", "positions", a, "through", b] -> {
      let a = index(s, a)
      let b = index(s, b)
      let assert True = a <= b
      Ok(list.append(
        list.take(s, a),
        list.append(
          list.take(list.drop(s, a), b - a + 1) |> list.reverse,
          list.drop(s, b + 1),
        ),
      ))
    }
    ["move", "position", a, "to", "position", b] -> {
      let a = index(s, a)
      let b = index(s, b)
      let #(a, b) = case inverse {
        True -> #(b, a)
        False -> #(a, b)
      }
      let c = at(s, a)
      let rest = list.append(list.take(s, a), list.drop(s, a + 1))
      Ok(list.append(list.take(rest, b), [c, ..list.drop(rest, b)]))
    }
    _ -> Error("Invalid instruction")
  }
}

fn solve(
  source: String,
  password: String,
  inverse: Bool,
) -> Result(String, String) {
  let chars = string.to_graphemes(password)
  let assert True =
    chars != [] && list.length(list.unique(chars)) == list.length(chars)
  let lines =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
  let lines = case inverse {
    True -> list.reverse(lines)
    False -> lines
  }
  list.try_fold(lines, chars, fn(s, line) { apply(s, line, inverse) })
  |> result.map(fn(chars) { string.join(chars, "") })
}

pub fn main() {
  let assert Ok("hcdefgba") =
    solve(
      "swap position 0 with position 7\nmove position 1 to position 6",
      "abcdefgh",
      False,
    )
  let op = "rotate based on position of letter d"
  let assert Ok(forward) = solve(op, "abcdefgh", False)
  let assert Ok("abcdefgh") = solve(op, forward, True)
  let assert Error(_) =
    solve("rotate based on position of letter a", "abcde", True)
  let assert Ok(answer) = solve(aoc.read_input(), "abcdefgh", False)
  io.println("Gleam: " <> answer)
}
