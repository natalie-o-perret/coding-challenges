import aoc
import day23
import gleam/io

pub fn main() {
  day23.check()
  io.println("Gleam: " <> day23.solve(aoc.read_input(), 2))
}
