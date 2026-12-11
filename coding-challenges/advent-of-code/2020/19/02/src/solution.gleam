import aoc
import day19
import gleam/io

pub fn main() {
  day19.check()
  io.println("Gleam: " <> day19.solve(aoc.read_input(), 2))
}
