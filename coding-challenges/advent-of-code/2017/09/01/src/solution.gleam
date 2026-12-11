import aoc
import day09
import gleam/int
import gleam/io

pub fn main() {
  let assert 9 = day09.solve("{{<ab>},{<ab>},{<ab>},{<ab>}}", 1)
  let assert 0 = day09.solve("{{<!!>},{<!!>}}", 2)
  io.println("Gleam: " <> int.to_string(day09.solve(aoc.read_input(), 1)))
}
