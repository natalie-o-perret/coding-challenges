import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn lines(s: String) -> List(String) {
  string.split(string.replace(s, "\r", ""), "\n")
  |> list.filter(fn(l) { string.trim(l) != "" })
}

fn parse_number(s: String) -> Int {
  let assert Ok(n) = int.parse(string.trim(s))
  n
}

fn numbers(s: String) -> List(Int) {
  string.replace(s, "\t", " ")
  |> string.split(" ")
  |> list.filter(fn(s) { s != "" })
  |> list.map(parse_number)
}

pub fn solve(source: String, part2: Bool) -> Int {
  let rows =
    list.map(lines(source), fn(line) {
      let assert [a, b] = numbers(line)
      #(a, b)
    })
  let left = list.sort(list.map(rows, fn(r) { r.0 }), int.compare)
  let right = list.sort(list.map(rows, fn(r) { r.1 }), int.compare)
  case part2 {
    True ->
      list.fold(left, 0, fn(total, n) {
        total + n * list.length(list.filter(right, fn(m) { m == n }))
      })
    False ->
      list.fold(list.zip(left, right), 0, fn(total, p) {
        total + int.absolute_value(p.0 - p.1)
      })
  }
}

pub fn main() {
  let assert 2 = solve("1 3\n2 2\n3 3\n", False)
  let assert 8 = solve("1 3\n2 2\n3 3\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
