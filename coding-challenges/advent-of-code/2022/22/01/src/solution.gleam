import aoc
import aoc2022/day22
import gleam/io

pub fn main() {
  day22.self_test(1)
  io.println("Gleam: " <> day22.solve(aoc.read_input(), 1))
}
