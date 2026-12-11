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

fn direction(row: List(Int), sign: Int) -> Bool {
  case row {
    [a, b, ..rest] -> {
      let delta = { b - a } * sign
      delta >= 1 && delta <= 3 && direction([b, ..rest], sign)
    }
    _ -> True
  }
}

fn safe(row: List(Int)) -> Bool {
  direction(row, 1) || direction(row, -1)
}

pub fn solve(source: String, part2: Bool) -> Int {
  lines(source)
  |> list.map(numbers)
  |> list.filter(fn(row) {
    safe(row)
    || part2
    && list.any(list.index_map(row, fn(_, i) { i }), fn(i) {
      let candidate = list.append(list.take(row, i), list.drop(row, i + 1))
      safe(candidate)
    })
  })
  |> list.length
}

pub fn main() {
  let assert 2 = solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", False)
  let assert 5 = solve("1 2 3\n3 2 1\n1 5 6\n1 2 7 3\n1 1\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
