import aoc
import aoc2022/day15
import gleam/io

pub fn main() {
  day15.self_test(1)
  io.println("Gleam: " <> day15.solve(aoc.read_input(), 1))
}
