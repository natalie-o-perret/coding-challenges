import aoc
import aoc2022/day01
import gleam/io

pub fn main() {
  day01.self_test(2)
  io.println("Gleam: " <> day01.solve(aoc.read_input(), 2))
}
