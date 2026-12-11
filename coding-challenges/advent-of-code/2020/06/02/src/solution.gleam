import aoc
import day06
import gleam/int
import gleam/io

pub fn main() {
  let assert 2 = day06.solve("ab\nac\n\nb", 2)
  io.println("Gleam: " <> int.to_string(day06.solve(aoc.read_input(), 2)))
}
