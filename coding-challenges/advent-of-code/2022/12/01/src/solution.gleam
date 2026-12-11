import aoc
import aoc2022/day12
import gleam/io

pub fn main() {
  day12.self_test(1)
  io.println("Gleam: " <> day12.solve(aoc.read_input(), 1))
}
