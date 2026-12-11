import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub fn solve(source: String) -> Int {
  let values =
    source
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
    |> list.map(fn(s) {
      let assert Ok(n) = int.parse(s)
      n
    })
  let assert False = list.is_empty(values)
  int.sum(values)
}

pub fn main() {
  let assert 3 = solve("+1\n-2\n+3\n+1")
  let assert 0 = solve("-4\n+4")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
