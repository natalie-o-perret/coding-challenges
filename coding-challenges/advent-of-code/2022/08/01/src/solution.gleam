import aoc
import aoc2022/day08
import gleam/io

pub fn main() {
  day08.self_test(1)
  io.println("Gleam: " <> day08.solve(aoc.read_input(), 1))
}
