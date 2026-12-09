import aoc
import day18
import gleam/io

pub fn main() {
  day18.check()
  io.println("Gleam: " <> day18.solve(aoc.read_input(), 1))
}
