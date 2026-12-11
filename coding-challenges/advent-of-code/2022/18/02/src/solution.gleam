import aoc
import aoc2022/day18
import gleam/io

pub fn main() {
  day18.self_test(2)
  io.println("Gleam: " <> day18.solve(aoc.read_input(), 2))
}
