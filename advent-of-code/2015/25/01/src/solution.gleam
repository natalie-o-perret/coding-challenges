import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

fn positive(text: String) -> Result(Int, String) {
  let digits =
    text |> string.to_utf_codepoints |> list.map(string.utf_codepoint_to_int)
  case digits != [] && list.all(digits, fn(c) { c >= 48 && c <= 57 }) {
    False -> Error("Row and column must be positive integers")
    True ->
      case int.parse(text) {
        Ok(value) if value > 0 -> Ok(value)
        _ -> Error("Row and column must be positive")
      }
  }
}

fn labelled(
  words: List(String),
  row: Option(Int),
  column: Option(Int),
) -> Result(#(Int, Int), String) {
  case words {
    [] ->
      case row, column {
        Some(r), Some(c) -> Ok(#(r, c))
        _, _ -> Error("Expected one row and one column, or two integers")
      }
    ["row", value, ..rest] if row == None -> {
      use value <- result.try(positive(value))
      labelled(rest, Some(value), column)
    }
    ["column", value, ..rest] if column == None -> {
      use value <- result.try(positive(value))
      labelled(rest, row, Some(value))
    }
    ["row", ..] | ["column", ..] -> Error("Missing or duplicate coordinate")
    [_, ..rest] -> labelled(rest, row, column)
  }
}

fn parse(text: String) -> Result(#(Int, Int), String) {
  let pair =
    text
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(w) { w != "" })
  case pair {
    [r, c] ->
      case positive(r), positive(c) {
        Ok(r), Ok(c) -> Ok(#(r, c))
        _, _ -> parse_labelled(text)
      }
    _ -> parse_labelled(text)
  }
}

fn parse_labelled(text: String) -> Result(#(Int, Int), String) {
  let words =
    text
    |> string.lowercase
    |> string.to_utf_codepoints
    |> list.map(fn(c) {
      let n = string.utf_codepoint_to_int(c)
      case n >= 97 && n <= 122 || n >= 48 && n <= 57 || n == 43 || n == 45 {
        True -> string.from_utf_codepoints([c])
        False -> " "
      }
    })
    |> string.join("")
    |> string.split(" ")
    |> list.filter(fn(w) { w != "" })
  labelled(words, None, None)
}

fn mod_power(base: Int, exponent: Int, value: Int) -> Int {
  case exponent {
    0 -> value
    _ ->
      mod_power(base * base % 33_554_393, exponent / 2, case exponent % 2 {
        1 -> value * base % 33_554_393
        _ -> value
      })
  }
}

fn code(row: Int, column: Int) -> Result(Int, String) {
  case row <= 0 || column <= 0 {
    True -> Error("Row and column must be positive")
    False -> {
      let diagonal = row + column - 2
      let index = diagonal * { diagonal + 1 } / 2 + column - 1
      Ok(20_151_125 * mod_power(252_533, index, 1) % 33_554_393)
    }
  }
}

pub fn main() {
  let assert Ok(20_151_125) = code(1, 1)
  let assert Ok(31_916_031) = code(2, 1)
  let assert Ok(18_749_137) = code(1, 2)
  let assert Ok(27_995_004) = code(6, 6)
  let assert Ok(#(6, 6)) = parse("row 6, column 6")
  let assert Ok(#(2, 1)) = parse(" 2\n1 ")
  let assert Ok(#(1, 2)) = parse("Ignore 17: column 2, row 1.")
  list.each(
    [
      "",
      "0 1",
      "-1 2",
      "1 2 3",
      "row 1",
      "row -1, column 2",
      "row 1, column 0",
      "row 1, row 2, column 3",
      "row 1x, column 2",
    ],
    fn(invalid) {
      let assert Error(_) = parse(invalid)
    },
  )
  list.each([#(0, 1), #(1, 0), #(-1, 2)], fn(pair) {
    let assert Error(_) = code(pair.0, pair.1)
  })
  let assert Ok(#(row, column)) = parse(aoc.read_input())
    as "Invalid grid coordinates"
  let assert Ok(answer) = code(row, column)
  io.println("Gleam: " <> int.to_string(answer))
}
