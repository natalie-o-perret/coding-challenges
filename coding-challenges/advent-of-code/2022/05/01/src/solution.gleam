import aoc
import aoc2022/day05
import gleam/io

pub fn main() {
  day05.self_test(1)
  io.println("Gleam: " <> day05.solve(aoc.read_input(), 1))
}
