import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn solve(source: String) -> Int {
  source
  |> string.trim
  |> string.to_utf_codepoints
  |> list.fold([], fn(stack, c) {
    let c = string.utf_codepoint_to_int(c)
    let assert True = c >= 65 && c <= 90 || c >= 97 && c <= 122
    case stack {
      [p, ..rest] if p - c == 32 || c - p == 32 -> rest
      _ -> [c, ..stack]
    }
  })
  |> list.length
}

pub fn main() {
  let assert 10 = solve("dabAcCaCBAcCcaDA")
  let assert 0 = solve("abBA")
  let assert 6 = solve("aabAAB")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
