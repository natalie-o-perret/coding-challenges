import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn trim_newlines(source: String) -> String {
  case string.ends_with(source, "\n") || string.ends_with(source, "\r") {
    True -> trim_newlines(string.drop_end(source, 1))
    False -> source
  }
}

fn password(source: String, clicks: Bool) -> Int {
  let text = trim_newlines(source)
  let lines = case text {
    "" -> []
    _ -> string.split(text, "\n")
  }
  let #(_, total) =
    list.fold(lines, #(50, 0), fn(state, raw) {
      let #(position, total) = state
      let assert Ok(#(direction, digits)) =
        string.pop_grapheme(trim_newlines(raw))
      let assert True =
        digits != ""
        && list.all(string.to_graphemes(digits), fn(c) {
          string.contains("0123456789", c)
        })
      let assert Ok(distance) = int.parse(digits)
      let assert True = distance >= 0 && distance <= 9_223_372_036_854_775_807
      let remainder = distance % 100
      let #(extra, next) = case direction {
        "R" -> #(position + remainder >= 100, { position + remainder } % 100)
        "L" -> #(
          position > 0 && remainder >= position,
          { position - remainder + 100 } % 100,
        )
        _ -> panic as "Expected L or R"
      }
      let crossings =
        distance
        / 100
        + case extra {
          True -> 1
          False -> 0
        }
      let increment = case clicks {
        True -> crossings
        False ->
          case next == 0 {
            True -> 1
            False -> 0
          }
      }
      #(next, total + increment)
    })
  total
}

pub fn main() {
  let example = "L50\nL100\nR200\nL0\nR1\nL101\nR1000"
  let assert 6 = password(example, False)
  let assert 16 = password(example, True)
  let assert 2 = password("L50\nL0\nR0\nL1\nR1", True)
  let assert 11 = password("R1050", True)
  let assert 11 = password("L1050", True)
  let assert 0 = password("", True)
  io.println("Gleam: " <> int.to_string(password(aoc.read_input(), False)))
}
