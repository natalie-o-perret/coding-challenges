import aoc
import aoc2022/day09
import gleam/io

pub fn main() {
  day09.self_test(1)
  io.println("Gleam: " <> day09.solve(aoc.read_input(), 1))
}
