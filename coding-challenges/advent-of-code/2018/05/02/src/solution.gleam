import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn solve(source: String) -> Int {
  let polymer =
    source
    |> string.trim
    |> string.to_utf_codepoints
    |> list.map(fn(c) {
      let c = string.utf_codepoint_to_int(c)
      let assert True = c >= 65 && c <= 90 || c >= 97 && c <= 122
      c
    })
  int.range(97, 123, list.length(polymer), fn(best, skip) {
    let length =
      polymer
      |> list.fold([], fn(stack, c) {
        case c == skip || c + 32 == skip {
          True -> stack
          False ->
            case stack {
              [p, ..rest] if p - c == 32 || c - p == 32 -> rest
              _ -> [c, ..stack]
            }
        }
      })
      |> list.length
    int.min(best, length)
  })
}

pub fn main() {
  let assert 4 = solve("dabAcCaCBAcCcaDA")
  let assert 0 = solve("abBA")
  let assert 0 = solve("aabAAB")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
