import aoc
import gleam/int
import gleam/io
import gleam/string

fn after_zero(step: Int, count: Int) -> Int {
  let assert True = step >= 0 && count >= 0
  insert(step, count, 1, 0, 0)
}

fn insert(
  step: Int,
  count: Int,
  value: Int,
  position: Int,
  answer: Int,
) -> Int {
  case value > count {
    True -> answer
    False -> {
      let p = { position + step } % value + 1
      insert(step, count, value + 1, p, case p {
        1 -> value
        _ -> answer
      })
    }
  }
}

pub fn main() {
  let assert 9 = after_zero(3, 9)
  let assert 1 = after_zero(0, 9)
  let assert Ok(step) = int.parse(string.trim(aoc.read_input()))
  io.println("Gleam: " <> int.to_string(after_zero(step, 50_000_000)))
}
