import aoc
import day09
import gleam/int
import gleam/io

pub fn main() {
  let assert 8 = day09.solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 2)
  let assert 10 = day09.solve("<{o\"i!a,<{i<a>", 2)
  io.println("Gleam: " <> int.to_string(day09.solve(aoc.read_input(), 2)))
}
