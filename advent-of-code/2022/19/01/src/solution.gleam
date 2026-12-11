import aoc
import aoc2022/day19
import gleam/io

pub fn main() {
  day19.self_test(1)
  io.println("Gleam: " <> day19.solve(aoc.read_input(), 1))
}
