import aoc
import day22
import gleam/io

pub fn main() {
  day22.check()
  io.println("Gleam: " <> day22.solve(aoc.read_input(), 1))
}
