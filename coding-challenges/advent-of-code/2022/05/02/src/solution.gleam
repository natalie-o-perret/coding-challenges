import aoc
import aoc2022/day05
import gleam/io

pub fn main() {
  day05.self_test(2)
  io.println("Gleam: " <> day05.solve(aoc.read_input(), 2))
}
