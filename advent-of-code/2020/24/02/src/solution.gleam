import aoc
import day24
import gleam/io

pub fn main() {
  day24.check()
  io.println("Gleam: " <> day24.solve(aoc.read_input(), 2))
}
