import aoc
import gleam/int
import gleam/io
import gleam/string

pub type Buffer

@external(erlang, "fixed_array", "new")
fn new(size: Int) -> Buffer

@external(erlang, "fixed_array", "get")
fn get(array: Buffer, index: Int) -> Int

@external(erlang, "fixed_array", "set")
fn set(array: Buffer, index: Int, value: Int) -> Nil

fn fill(sat: Buffer, serial: Int, x: Int, y: Int) -> Nil {
  case y > 300 {
    True -> Nil
    False ->
      case x > 300 {
        True -> fill(sat, serial, 1, y + 1)
        False -> {
          let rack = x + 10
          let power = { { rack * y + serial } * rack / 100 } % 10 - 5
          let i = y * 301 + x
          set(
            sat,
            i,
            power + get(sat, i - 301) + get(sat, i - 1) - get(sat, i - 302),
          )
          fill(sat, serial, x + 1, y)
        }
      }
  }
}

fn search(
  sat: Buffer,
  maximum: Int,
  size: Int,
  x: Int,
  y: Int,
  best: Int,
  answer: #(Int, Int, Int),
) -> #(Int, Int, Int) {
  case size > maximum {
    True -> answer
    False ->
      case y > 300, x > 300 {
        True, _ ->
          search(sat, maximum, size + 1, size + 1, size + 1, best, answer)
        _, True -> search(sat, maximum, size, size, y + 1, best, answer)
        _, _ -> {
          let i = y * 301 + x
          let power =
            get(sat, i)
            - get(sat, i - size * 301)
            - get(sat, i - size)
            + get(sat, i - size * 302)
          case power > best {
            True ->
              search(sat, maximum, size, x + 1, y, power, #(
                x - size + 1,
                y - size + 1,
                size,
              ))
            False -> search(sat, maximum, size, x + 1, y, best, answer)
          }
        }
      }
  }
}

fn best_square(serial: Int, maximum: Int) -> #(Int, Int, Int) {
  let assert True = serial >= 0
  let sat = new(301 * 301)
  fill(sat, serial, 1, 1)
  let start = case maximum {
    3 -> 3
    _ -> 1
  }
  search(sat, maximum, start, start, start, -1_000_000, #(0, 0, 0))
}

fn solve(source: String) -> String {
  let assert Ok(serial) = int.parse(string.trim(source))
  let #(x, y, size) = best_square(serial, 300)
  int.to_string(x) <> "," <> int.to_string(y) <> "," <> int.to_string(size)
}

pub fn main() {
  let assert #(33, 45, 3) = best_square(18, 3)
  let assert "90,269,16" = solve("18")
  let assert "232,251,12" = solve("42")
  io.println("Gleam: " <> solve(aoc.read_input()))
}
