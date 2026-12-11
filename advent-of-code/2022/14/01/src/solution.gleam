import aoc
import aoc2022/day14
import gleam/io

pub fn main() {
  day14.self_test(1)
  io.println("Gleam: " <> day14.solve(aoc.read_input(), 1))
}
