import aoc
import aoc2022/day03
import gleam/io

pub fn main() {
  day03.self_test(2)
  io.println("Gleam: " <> day03.solve(aoc.read_input(), 2))
}
