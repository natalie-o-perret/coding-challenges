import aoc
import aoc2022/day15
import gleam/io

pub fn main() {
  day15.self_test(2)
  io.println("Gleam: " <> day15.solve(aoc.read_input(), 2))
}
