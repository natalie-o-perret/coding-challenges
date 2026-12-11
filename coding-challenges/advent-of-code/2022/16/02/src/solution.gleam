import aoc
import aoc2022/day16
import gleam/io

pub fn main() {
  day16.self_test(2)
  io.println("Gleam: " <> day16.solve(aoc.read_input(), 2))
}
