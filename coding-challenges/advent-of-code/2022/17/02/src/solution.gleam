import aoc
import aoc2022/day17
import gleam/io

pub fn main() {
  day17.self_test(2)
  io.println("Gleam: " <> day17.solve(aoc.read_input(), 2))
}
