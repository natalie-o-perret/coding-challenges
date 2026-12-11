import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn number(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
    })
  let assert Ok(n) = int.parse(s)
  n
}

fn solve(source: String) -> Int {
  let assert [ranges, ids] =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim
    |> string.split("\n\n")
  let ranges =
    ranges
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [low, high] = string.split(line, "-")
      let low = number(low)
      let high = number(high)
      let assert True = low <= high
      #(low, high)
    })
  ids
  |> string.split("\n")
  |> list.map(number)
  |> list.filter(fn(id) { list.any(ranges, fn(r) { r.0 <= id && id <= r.1 }) })
  |> list.length
}

pub fn main() {
  let assert 3 = solve("2-4\n4-6\n9-9\n\n1\n2\n6\n9\n")
  let assert 2 = solve("0-0\n\n0\n0\n1\n")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
