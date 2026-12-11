import aoc
import aoc2022/day11
import gleam/io

pub fn main() {
  day11.self_test(1)
  io.println("Gleam: " <> day11.solve(aoc.read_input(), 1))
}
