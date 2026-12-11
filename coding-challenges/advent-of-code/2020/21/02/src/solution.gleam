import aoc
import day21
import gleam/io

pub fn main() {
  day21.check()
  io.println("Gleam: " <> day21.solve(aoc.read_input(), 2))
}
