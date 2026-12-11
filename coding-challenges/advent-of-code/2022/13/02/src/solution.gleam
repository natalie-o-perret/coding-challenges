import aoc
import aoc2022/day13
import gleam/io

pub fn main() {
  day13.self_test(2)
  io.println("Gleam: " <> day13.solve(aoc.read_input(), 2))
}
