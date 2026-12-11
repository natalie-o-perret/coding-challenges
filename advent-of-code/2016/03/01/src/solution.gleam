import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  let assert True = n >= 0
  n
}

fn columns(rows: List(List(Int))) -> List(List(Int)) {
  case rows {
    [] -> []
    [a, b, c, ..rest] ->
      list.map([0, 1, 2], fn(j) { [at(a, j), at(b, j), at(c, j)] })
      |> list.append(columns(rest))
    _ -> panic as "incomplete column group"
  }
}

fn solve(source: String, part: Int) -> String {
  let rows =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) {
      let r =
        line
        |> string.split(" ")
        |> list.flat_map(fn(word) { string.split(word, "\t") })
        |> list.filter(fn(n) { string.trim(n) != "" })
        |> list.map(fn(n) { number(string.trim(n)) })
      let assert True = list.length(r) == 3 && list.all(r, fn(n) { n > 0 })
      r
    })
  let rows = case part {
    1 -> rows
    _ -> columns(rows)
  }
  rows
  |> list.filter(fn(r) {
    let assert [a, b, c] = list.sort(r, int.compare)
    a > c - b
  })
  |> list.length
  |> int.to_string
}

pub fn main() {
  let assert True =
    solve(
      "101 301 501\n102 302 502\n103 303 503\n201 401 601\n202 402 602\n203 403 603",
      1,
    )
    == at(["3", "6"], 1 - 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 1))
}
