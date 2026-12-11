import aoc
import aoc2022/day20
import gleam/io

pub fn main() {
  day20.self_test(2)
  io.println("Gleam: " <> day20.solve(aoc.read_input(), 2))
}
