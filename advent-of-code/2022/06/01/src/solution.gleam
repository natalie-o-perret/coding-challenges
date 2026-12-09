import aoc
import aoc2022/day06
import gleam/io

pub fn main() {
  day06.self_test(1)
  io.println("Gleam: " <> day06.solve(aoc.read_input(), 1))
}
