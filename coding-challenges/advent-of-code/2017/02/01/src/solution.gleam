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

fn words(s: String) -> List(String) {
  s
  |> string.replace("\t", " ")
  |> string.replace("\r", " ")
  |> string.replace("\n", " ")
  |> string.split(" ")
  |> list.filter(fn(w) { w != "" })
}

fn lines(s: String) -> List(String) {
  s |> string.trim |> string.split("\n")
}

fn pairs(row: List(Int)) -> List(Int) {
  case row {
    [] -> []
    [a, ..rest] ->
      list.filter_map(rest, fn(b) {
        let x = int.max(a, b)
        let y = int.min(a, b)
        case x % y == 0 {
          True -> Ok(x / y)
          False -> Error(Nil)
        }
      })
      |> list.append(pairs(rest))
  }
}

fn solve(source: String, part: Int) -> String {
  list.fold(lines(source), 0, fn(sum, line) {
    let row = words(line) |> list.map(number)
    require(!list.is_empty(row) && list.all(row, fn(v) { v > 0 }))
    let assert [first, ..rest] = row
    let value = case part {
      1 -> list.fold(rest, first, int.max) - list.fold(rest, first, int.min)
      _ -> {
        let assert [quotient] = pairs(row)
        quotient
      }
    }
    sum + value
  })
  |> int.to_string
}

pub fn main() {
  let assert "8" = solve("2 4\n3 9", 1)

  let assert "18" = solve("5 9 2 8\n9 4 7 3\n3 8 6 5", 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 1))
}
