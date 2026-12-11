import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn encoding_overhead(literal: String) -> Int {
  literal
  |> string.to_utf_codepoints
  |> list.fold(2, fn(total, codepoint) {
    case string.utf_codepoint_to_int(codepoint) {
      34 | 92 -> total + 1
      _ -> total
    }
  })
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
  let assert 19 =
    list.fold(sample, 0, fn(total, line) { total + encoding_overhead(line) })
  let assert 6 = encoding_overhead("\"\\\\\"")
  let assert 4 = encoding_overhead("\"é🙂\"")
  let assert 2 = encoding_overhead("")
  let lines = input_lines(aoc.read_input())
  let answer =
    list.fold(lines, 0, fn(total, line) { total + encoding_overhead(line) })
  io.println("Gleam: " <> int.to_string(answer))
}
