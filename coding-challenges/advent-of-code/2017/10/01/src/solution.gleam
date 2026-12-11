import aoc
import aoc2017/knot
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn strip_newlines(s) {
  case string.ends_with(s, "\n") || string.ends_with(s, "\r") {
    True -> strip_newlines(string.drop_end(s, 1))
    False -> s
  }
}

fn solve(source) {
  let lengths =
    list.map(string.split(strip_newlines(source), ","), fn(s) {
      let assert Ok(n) = int.parse(s)
      let assert True = n >= 0 && n <= 256
      n
    })
  let assert [a, b, ..] = knot.sparse(lengths, 256, 1)
  a * b
}

pub fn main() {
  let assert [3, 4, ..] = knot.sparse([3, 4, 1, 5], 5, 1)
  let assert 0 = solve("1,2,3")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
