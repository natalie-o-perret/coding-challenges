import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn is_hex(codepoint: Int) -> Bool {
  codepoint >= 48
  && codepoint <= 57
  || codepoint >= 65
  && codepoint <= 70
  || codepoint >= 97
  && codepoint <= 102
}

fn scan(chars: List(Int), overhead: Int) -> Result(Int, Nil) {
  case chars {
    [34] -> Ok(overhead)
    [92, 92, ..rest] | [92, 34, ..rest] -> scan(rest, overhead + 1)
    [92, 120, a, b, ..rest] -> {
      case is_hex(a) && is_hex(b) {
        True -> scan(rest, overhead + 3)
        False -> Error(Nil)
      }
    }
    [c, ..rest] if c != 34 && c != 92 && c >= 32 -> scan(rest, overhead)
    _ -> Error(Nil)
  }
}

fn literal_overhead(literal: String) -> Result(Int, Nil) {
  let chars =
    literal |> string.to_utf_codepoints |> list.map(string.utf_codepoint_to_int)
  case chars {
    [34, ..rest] -> scan(rest, 2)
    _ -> Error(Nil)
  }
}

fn input_lines(source: String) -> List(String) {
  let lines = source |> string.replace("\r\n", "\n") |> string.split("\n")
  case list.reverse(lines) {
    ["", ..rest] -> list.reverse(rest)
    _ -> lines
  }
}

pub fn main() {
  let sample = ["\"\"", "\"abc\"", "\"aaa\\\"aaa\"", "\"\\x27\""]
  let assert 12 =
    list.fold(sample, 0, fn(total, line) {
      let assert Ok(value) = literal_overhead(line)
      total + value
    })
  let assert Ok(3) = literal_overhead("\"\\\\\"")
  let assert Ok(2) = literal_overhead("\"é🙂\"")
  list.each(
    [
      "",
      "\"",
      "abc",
      "\"\\q\"",
      "\"\\x0\"",
      "\"\\xgg\"",
      "\"a\"b\"",
      "\"\\\"",
      "\"\t\"",
    ],
    fn(invalid) {
      let assert Error(Nil) = literal_overhead(invalid)
    },
  )
  let lines = input_lines(aoc.read_input())
  let answer =
    list.fold(lines, 0, fn(total, line) {
      let assert Ok(value) = literal_overhead(line)
      total + value
    })
  io.println("Gleam: " <> int.to_string(answer))
}
