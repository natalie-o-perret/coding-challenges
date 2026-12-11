import aoc
import aoc2022/day04
import gleam/io

pub fn main() {
  day04.self_test(1)
  io.println("Gleam: " <> day04.solve(aoc.read_input(), 1))
}
