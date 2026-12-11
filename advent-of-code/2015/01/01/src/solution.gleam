import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn calculate_floor(source: String) -> Int {
  source
  |> string.to_graphemes
  |> list.fold(0, fn(floor, character) {
    case character {
      "(" -> floor + 1
      ")" -> floor - 1
      _ -> floor
    }
  })
}

pub fn main() {
  let assert 0 = calculate_floor("(())")
  let assert 0 = calculate_floor("()()")
  let assert 3 = calculate_floor("(((")
  let assert 3 = calculate_floor("(()(()(")
  let assert 3 = calculate_floor("))(((((")
  let assert -1 = calculate_floor("())")
  let assert -1 = calculate_floor("))(")
  let assert -3 = calculate_floor(")))")
  let assert -3 = calculate_floor(")())())")
  let assert 0 = calculate_floor("")

  io.println("Gleam: " <> int.to_string(calculate_floor(aoc.read_input())))
}
