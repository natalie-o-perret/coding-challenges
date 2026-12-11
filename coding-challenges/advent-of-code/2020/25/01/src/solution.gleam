import aoc
import day25
import gleam/io

pub fn main() {
  day25.check()
  io.println("Gleam: " <> day25.solve(aoc.read_input(), 1))
}
