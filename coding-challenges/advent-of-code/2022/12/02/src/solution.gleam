import aoc
import aoc2022/day12
import gleam/io

pub fn main() {
  day12.self_test(2)
  io.println("Gleam: " <> day12.solve(aoc.read_input(), 2))
}
