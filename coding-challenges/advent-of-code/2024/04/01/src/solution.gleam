import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn grid(s: String) -> List(List(String)) {
  let rows =
    string.split(string.trim_end(string.replace(s, "\r", "")), "\n")
    |> list.map(string.to_graphemes)
  let assert [first, ..] = rows
  let assert True =
    !list.is_empty(first)
    && list.all(rows, fn(r) { list.length(r) == list.length(first) })
  rows
}

fn at(g: List(List(String)), x: Int, y: Int) -> String {
  case x < 0 || y < 0 {
    True -> "."
    False ->
      case list.first(list.drop(g, y)) {
        Error(_) -> "."
        Ok(row) ->
          case list.first(list.drop(row, x)) {
            Ok(c) -> c
            Error(_) -> "."
          }
      }
  }
}

fn cells(g: List(List(String))) -> List(#(Int, Int, String)) {
  list.index_map(g, fn(row, y) { list.index_map(row, fn(c, x) { #(x, y, c) }) })
  |> list.flatten
}

fn pair(a: String, b: String) -> Bool {
  a == "M" && b == "S" || a == "S" && b == "M"
}

pub fn solve(source: String, part2: Bool) -> Int {
  let g = grid(source)
  list.fold(cells(g), 0, fn(total, cell) {
    let #(x, y, _) = cell
    let count = case part2 {
      True ->
        case
          at(g, x, y) == "A"
          && pair(at(g, x - 1, y - 1), at(g, x + 1, y + 1))
          && pair(at(g, x + 1, y - 1), at(g, x - 1, y + 1))
        {
          True -> 1
          False -> 0
        }
      False ->
        list.fold([-1, 0, 1], 0, fn(n, dy) {
          n
          + list.length(
            list.filter([-1, 0, 1], fn(dx) {
              { dx != 0 || dy != 0 }
              && list.all([#(0, "X"), #(1, "M"), #(2, "A"), #(3, "S")], fn(p) {
                at(g, x + p.0 * dx, y + p.0 * dy) == p.1
              })
            }),
          )
        })
    }
    total + count
  })
}

pub fn main() {
  let assert 3 =
    solve(
      "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n",
      False,
    )
  let assert 1 =
    solve(
      "XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n",
      True,
    )
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
