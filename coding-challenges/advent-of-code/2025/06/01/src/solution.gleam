import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn tokens(row: String) -> List(String) {
  row |> string.split(" ") |> list.filter(fn(s) { s != "" })
}

fn problems(rows: List(List(Int)), ops: List(String), total: Int) -> Int {
  case ops {
    [] -> {
      let assert True = list.all(rows, fn(r) { r == [] })
      total
    }
    [op, ..rest] -> {
      let values =
        list.map(rows, fn(row) {
          let assert [n, ..] = row
          n
        })
      let tails =
        list.map(rows, fn(row) {
          let assert [_, ..tail] = row
          tail
        })
      let value = case op {
        "+" -> int.sum(values)
        "*" -> list.fold(values, 1, fn(a, b) { a * b })
        _ -> panic as "invalid operator"
      }
      problems(tails, rest, total + value)
    }
  }
}

fn solve(source: String) -> Int {
  let rows =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim_end
    |> string.split("\n")
    |> list.reverse
  let assert [operators, ..data] = rows
  let ops = tokens(operators)
  let assert True =
    ops != []
    && data != []
    && list.all(string.to_graphemes(operators), fn(c) {
      list.contains([" ", "+", "*"], c)
    })
  let numbers =
    list.map(data, fn(row) {
      let assert True =
        list.all(string.to_graphemes(row), fn(c) {
          list.contains(
            [" ", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
            c,
          )
        })
      let ns =
        list.map(tokens(row), fn(s) {
          let assert Ok(n) = int.parse(s)
          n
        })
      let assert True = list.length(ns) == list.length(ops)
      ns
    })
  problems(numbers, ops, 0)
}

pub fn main() {
  let assert 91 = solve(" 12   3\n  4  25\n +   * \n")
  let assert 3 = solve("1 0\n2 3\n+ *\n")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
