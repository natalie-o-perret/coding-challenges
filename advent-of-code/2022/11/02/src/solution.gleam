import aoc
import aoc2022/day11
import gleam/io

pub fn main() {
  day11.self_test(2)
  io.println("Gleam: " <> day11.solve(aoc.read_input(), 2))
}
