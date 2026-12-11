import aoc
import aoc2022/day16
import gleam/io

pub fn main() {
  day16.self_test(1)
  io.println("Gleam: " <> day16.solve(aoc.read_input(), 1))
}
