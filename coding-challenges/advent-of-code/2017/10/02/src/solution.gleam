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
  knot.hash(strip_newlines(source))
  |> list.map(fn(b) {
    let assert Ok(s) = int.to_base_string(b, 16)
    string.lowercase(string.pad_start(s, 2, "0"))
  })
  |> string.concat
}

pub fn main() {
  let assert "a2582a3a0e66e6e86e3812dcb672a272" = solve("")
  let assert "3efbe78a8d82f29979031a4aa0b16a9d" = solve("1,2,3\n")
  io.println("Gleam: " <> solve(aoc.read_input()))
}
