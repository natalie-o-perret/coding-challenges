import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn require(condition: Bool) {
  let assert True = condition
  Nil
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}

fn solve(source: String, part: Int) -> String {
  let digits = string.trim(source) |> string.to_graphemes
  let n = list.length(digits)
  require(n > 0 && { part == 1 || n % 2 == 0 })
  let numbers =
    list.map(digits, fn(c) {
      let n = number(c)
      require(n >= 0 && n <= 9 && string.length(c) == 1)
      n
    })
  let step = case part {
    1 -> 1
    _ -> n / 2
  }
  list.zip(
    numbers,
    list.append(list.drop(numbers, step), list.take(numbers, step)),
  )
  |> list.fold(0, fn(sum, pair) {
    case pair.0 == pair.1 {
      True -> sum + pair.0
      False -> sum
    }
  })
  |> int.to_string
}

pub fn main() {
  let assert "0" = solve("1212", 1)
  let assert "4" = solve("1111", 1)

  let assert "3" = solve("1122", 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 1))
}
