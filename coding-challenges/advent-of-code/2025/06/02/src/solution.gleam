import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn columns(rows: List(List(String))) -> List(List(String)) {
  case rows {
    [] | [[], ..] -> []
    _ -> {
      let heads =
        list.map(rows, fn(row) {
          let assert [head, ..] = row
          head
        })
      let tails =
        list.map(rows, fn(row) {
          let assert [_, ..tail] = row
          tail
        })
      [heads, ..columns(tails)]
    }
  }
}

fn scan(
  cols: List(List(String)),
  values: List(Int),
  ops: List(String),
  total: Int,
  count: Int,
) -> Int {
  case cols {
    [] -> {
      let assert True = count > 0
      total
    }
    [column, ..rest] -> {
      case list.all(column, fn(c) { c == " " }) {
        True ->
          case #(values, ops) {
            #([], []) -> scan(rest, [], [], total, count)
            #([_, ..], [op]) -> {
              let value = case op {
                "+" -> int.sum(values)
                "*" -> list.fold(values, 1, fn(a, b) { a * b })
                _ -> panic as "invalid operator"
              }
              scan(rest, [], [], total + value, count + 1)
            }
            _ -> panic as "expected one operator per problem"
          }
        False -> {
          let assert [op, ..digits] = list.reverse(column)
          let digits =
            digits
            |> list.reverse
            |> list.filter(fn(c) { c != " " })
            |> string.join("")
          let values = case digits {
            "" -> values
            _ -> {
              let assert Ok(n) = int.parse(digits)
              [n, ..values]
            }
          }
          let ops = case op {
            " " -> ops
            _ -> [op, ..ops]
          }
          scan(rest, values, ops, total, count)
        }
      }
    }
  }
}

fn solve(source: String) -> Int {
  let rows =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim_end
    |> string.split("\n")
  let assert [operators, ..data] = list.reverse(rows)
  let assert True =
    data != []
    && list.all(string.to_graphemes(operators), fn(c) {
      list.contains([" ", "+", "*"], c)
    })
  let assert True =
    list.all(data, fn(row) {
      list.all(string.to_graphemes(row), fn(c) {
        list.contains(
          [" ", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
          c,
        )
      })
    })
  let width = list.fold(rows, 0, fn(n, row) { int.max(n, string.length(row)) })
  let cols =
    rows
    |> list.map(fn(row) {
      string.pad_end(row, width, " ") |> string.to_graphemes
    })
    |> columns
  scan(list.append(cols, [list.repeat(" ", list.length(rows))]), [], [], 0, 0)
}

pub fn main() {
  let assert 95 = solve(" 12   3\n  4  25\n +   * \n")
  let assert 15 = solve("1 0\n2 3\n+ *\n")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
