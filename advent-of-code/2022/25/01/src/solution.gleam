import aoc
import aoc2022/day25
import gleam/io

pub fn main() {
  day25.self_test(1)
  io.println("Gleam: " <> day25.solve(aoc.read_input(), 1))
}
