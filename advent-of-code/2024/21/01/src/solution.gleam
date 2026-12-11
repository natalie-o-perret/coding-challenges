import aoc
import day21
import gleam/int
import gleam/io

pub fn main() {
  let assert 1972 = day21.solve("029A", 2)
  let assert 126_384 = day21.solve("029A\n980A\n179A\n456A\n379A", 2)
  io.println("Gleam: " <> int.to_string(day21.solve(aoc.read_input(), 2)))
}
